"""lmv2.py: the LMV2 video baker (flux 1.5.9, firmware ADR-0145, Accepted: Bao D68). Standard library only.

LMV2 (little endian), 32 B header:
  0 "LMV2" | 4 u16 w | 6 u16 h | 8 u8 pix (the frame the card gets: 1 RGB565, 2 RGB888, as LMV1) | 9 u8 fps 1..60
  10 u8 codec (1 PD8, 2 BC1) | 11 u8 0 | 12 u32 frames | 16 u16 key_every | 18 u16 n_pal | 20 u32 max_rec
  24 u32 data_off (multiple of 4) | 28 u32 0
  32: palette, n_pal entries of pix (u16 LE RGB565 or R, G, B), zero padded to 4; then u32 key_off[ceil(frames /
  key_every)] (file offset of the record of each key frame); then at data_off the frames.
PD8 (codec 1): one palette of <= 256 colours for the clip. Frame k = record {u32 len, len bytes of raw DEFLATE} that
  inflates to w * h bytes: the indices (k % key_every == 0, a key frame) or indices XOR the indices of frame k - 1.
  max_rec = the largest len (the reader's buffer). Lossless when the clip has <= 256 colours.
BC1 (codec 2): every frame is ceil(w/4) * ceil(h/4) blocks of 8 B {u16 c0, u16 c1 (RGB565), u32 sel (2 bit per pixel,
  pixel y*4+x at bit 2*(y*4+x))}, fixed size, no records, no key table (key_every 1, n_pal 0, max_rec = frame bytes).
  Colours, 8 bit per channel after the 565 expansion (v << 3 | v >> 2, v << 2 | v >> 4): p0 = c0, p1 = c1,
  p2 = (2*p0 + p1 + 1) // 3, p3 = (p0 + 2*p1 + 1) // 3, always (no 3-colour mode whatever the order of c0, c1).
Input and decoded output here are LMV1 clips (lmv.py), so a round trip is a byte compare."""
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # python3 -I drops the script's directory
import lmv  # noqa: E402

MAGIC = b"LMV2"
HDR = 32
CODEC_PD8, CODEC_BC1 = 1, 2
KEY_DEFAULT = 30


class Lmv2Error(Exception):
    pass


def _deflate(b):
    """raw DEFLATE = zlib.compress(b, 9) without its 2 B header and Adler-32: the stream pdom-ts/zdeflate.ts
    (zlibCompress9) reproduces byte for byte, so the Studio baker gives the same file, hence the same content name"""
    return zlib.compress(b, 9)[2:-4]


def _pixels(frame, pix):
    """one frame's pixels as ints (RGB565 value, or r << 16 | g << 8 | b)"""
    if pix == lmv.PIX_RGB565:
        return struct.unpack("<%dH" % (len(frame) // 2), frame)
    return [frame[i] << 16 | frame[i + 1] << 8 | frame[i + 2] for i in range(0, len(frame), 3)]


def _rgb8(c, pix):
    if pix == lmv.PIX_RGB565:
        r, g, b = c >> 11, (c >> 5) & 63, c & 31
        return r << 3 | r >> 2, g << 2 | g >> 4, b << 3 | b >> 2
    return c >> 16, (c >> 8) & 255, c & 255


def _pack(r, g, b, pix):
    """8 bit r, g, b -> a pixel value of pix (truncating, the inverse of _rgb8)"""
    return (r >> 3) << 11 | (g >> 2) << 5 | b >> 3 if pix == lmv.PIX_RGB565 else r << 16 | g << 8 | b


def _put(vals, pix):
    if pix == lmv.PIX_RGB565:
        return struct.pack("<%dH" % len(vals), *vals)
    return b"".join(bytes((v >> 16, (v >> 8) & 255, v & 255)) for v in vals)


def _frames(src):
    w, h, pix, fps, n = lmv.parse(src)
    fb = h * lmv.row_bytes(pix, w)
    return w, h, pix, fps, [src[lmv.HDR + k * fb:lmv.HDR + (k + 1) * fb] for k in range(n)]


def palette(hist, pix, n=256):
    """median cut over a colour histogram {pixel value: count} -> (palette values, {pixel value: index}).
    <= n colours: the colours themselves, sorted (lossless)."""
    if len(hist) <= n:
        pal = sorted(hist)
        return pal, {c: i for i, c in enumerate(pal)}

    def box(ents):  # (score, axis, entries); entries (rgb8, count, value)
        best, axis = -1, 0
        for a in range(3):
            v = [e[0][a] for e in ents]
            if max(v) - min(v) > best:
                best, axis = max(v) - min(v), a
        return best * sum(e[1] for e in ents) ** 0.5 if len(ents) > 1 else -1, axis, ents

    boxes = [box([(_rgb8(c, pix), k, c) for c, k in hist.items()])]
    while len(boxes) < n:
        i = max(range(len(boxes)), key=lambda j: boxes[j][0])
        score, axis, ents = boxes[i]
        if score <= 0:
            break
        ents.sort(key=lambda e: e[0][axis])
        half, acc, cut = sum(e[1] for e in ents) / 2, 0, 1
        for j, e in enumerate(ents[:-1]):
            acc += e[1]
            cut = j + 1
            if acc >= half:
                break
        boxes[i:i + 1] = [box(ents[:cut]), box(ents[cut:])]
    pal, index = [], {}
    for i, (_, _, ents) in enumerate(boxes):
        t = sum(e[1] for e in ents)
        pal.append(_pack(*[int(sum(e[0][a] * e[1] for e in ents) / t + 0.5) for a in range(3)], pix))
        for e in ents:
            index[e[2]] = i
    return pal, index


def _xor(a, b):
    return (int.from_bytes(a, "little") ^ int.from_bytes(b, "little")).to_bytes(len(a), "little")


def _header(w, h, pix, fps, codec, n, key, n_pal, max_rec, data_off):
    return MAGIC + struct.pack("<HHBBBBIHHIII", w, h, pix, fps, codec, 0, n, key, n_pal, max_rec, data_off, 0)


def encode_pd8(src, key=KEY_DEFAULT):
    w, h, pix, fps, frames = _frames(src)
    px = [_pixels(f, pix) for f in frames]
    hist = {}
    for p in px:
        for c in p:
            hist[c] = hist.get(c, 0) + 1
    pal, index = palette(hist, pix)
    recs, prev = [], None
    for k, p in enumerate(px):
        idx = bytes(index[c] for c in p)
        recs.append(_deflate(idx if k % key == 0 else _xor(idx, prev)))
        prev = idx
    palb = _put(pal, pix)
    palb += bytes(-len(palb) % 4)
    nkeys = (len(recs) + key - 1) // key
    data_off = HDR + len(palb) + 4 * nkeys
    offs, at = [], data_off
    for r in recs:
        offs.append(at)
        at += 4 + len(r)
    out = bytearray(_header(w, h, pix, fps, CODEC_PD8, len(recs), key, len(pal), max(map(len, recs)), data_off))
    out += palb + struct.pack("<%dI" % nkeys, *offs[::key])
    for r in recs:
        out += struct.pack("<I", len(r)) + r
    return bytes(out)


def _bc1_colours(c0, c1):
    p0, p1 = _rgb8(c0, lmv.PIX_RGB565), _rgb8(c1, lmv.PIX_RGB565)
    return (p0, p1, tuple((2 * a + b + 1) // 3 for a, b in zip(p0, p1)),
            tuple((a + 2 * b + 1) // 3 for a, b in zip(p0, p1)))


def encode_bc1(src):
    # ponytail: range fit (brightest / darkest pixel of the block as end points), pure Python, ~1 ms per block;
    # a cluster fit or a C / wasm baker when quality or bake time matters (phase B)
    w, h, pix, fps, frames = _frames(src)
    bw, bh = (w + 3) // 4, (h + 3) // 4
    out = bytearray(_header(w, h, pix, fps, CODEC_BC1, len(frames), 1, 0, bw * bh * 8, HDR))
    for f in frames:
        rgb = [_rgb8(c, pix) for c in _pixels(f, pix)]
        for by in range(bh):
            for bx in range(bw):
                blk = [rgb[min(h - 1, by * 4 + y) * w + min(w - 1, bx * 4 + x)] for y in range(4) for x in range(4)]
                lum = [2 * r + 5 * g + b for r, g, b in blk]
                c0, c1 = [(r * 31 + 127) // 255 << 11 | (g * 63 + 127) // 255 << 5 | (b * 31 + 127) // 255
                          for r, g, b in (blk[lum.index(max(lum))], blk[lum.index(min(lum))])]
                cols = _bc1_colours(c0, c1)
                sel = 0
                for i, (r, g, b) in enumerate(blk):
                    d = [(r - p[0]) ** 2 + (g - p[1]) ** 2 + (b - p[2]) ** 2 for p in cols]
                    sel |= d.index(min(d)) << 2 * i
                out += struct.pack("<HHI", c0, c1, sel)
    return bytes(out)


def parse(d):
    """header dict of an LMV2 file, checked as the card will check it"""
    if len(d) < HDR or d[:4] != MAGIC:
        raise Lmv2Error("not an LMV2 file")
    w, h, pix, fps, codec, z, n, key, n_pal, max_rec, data_off, z2 = struct.unpack_from("<HHBBBBIHHIII", d, 4)
    if not (w and h and pix in (1, 2) and 1 <= fps <= 60 and n and key and z == 0 and z2 == 0 and data_off % 4 == 0):
        raise Lmv2Error("LMV2 header")
    q = dict(w=w, h=h, pix=pix, fps=fps, codec=codec, frames=n, key=key, n_pal=n_pal, max_rec=max_rec,
             data_off=data_off)
    if codec == CODEC_BC1:
        fb = ((w + 3) // 4) * ((h + 3) // 4) * 8
        if (key, n_pal, max_rec, data_off) != (1, 0, fb, HDR) or len(d) != HDR + n * fb:
            raise Lmv2Error("LMV2 BC1 layout")
    elif codec == CODEC_PD8:
        palb = n_pal * (2 if pix == 1 else 3)
        nkeys = (n + key - 1) // key
        if not 1 <= n_pal <= 256 or data_off != HDR + palb + (-palb % 4) + 4 * nkeys or data_off > len(d):
            raise Lmv2Error("LMV2 PD8 layout")
        if max_rec > w * h + 5 * (w * h // 65535 + 1) + 64:  # the bound a stored-block DEFLATE gives; card buffer cap
            raise Lmv2Error("LMV2 max_rec")
    else:
        raise Lmv2Error("LMV2 codec %d" % codec)
    return q


def decode(d):
    """the LMV1 clip an LMV2 file plays as (reference decoder)"""
    q = parse(d)
    w, h, pix, n = q["w"], q["h"], q["pix"], q["frames"]
    out = bytearray(lmv.MAGIC + struct.pack("<HHBBHI", w, h, pix, q["fps"], 0, n) + bytes(16))
    if q["codec"] == CODEC_BC1:
        bw, bh = (w + 3) // 4, (h + 3) // 4
        at = HDR
        for _ in range(n):
            fr = [0] * (w * h)
            for by in range(bh):
                for bx in range(bw):
                    c0, c1, sel = struct.unpack_from("<HHI", d, at)
                    at += 8
                    cols = [_pack(*p, pix) for p in _bc1_colours(c0, c1)]
                    for i in range(16):
                        x, y = bx * 4 + (i & 3), by * 4 + (i >> 2)
                        if x < w and y < h:
                            fr[y * w + x] = cols[(sel >> 2 * i) & 3]
            out += _put(fr, pix)
        return bytes(out)
    palb = q["n_pal"] * (2 if pix == 1 else 3)
    pal = list(_pixels(d[HDR:HDR + palb], pix))
    nkeys = (n + q["key"] - 1) // q["key"]
    keys = struct.unpack_from("<%dI" % nkeys, d, q["data_off"] - 4 * nkeys)
    at, prev = q["data_off"], None
    for k in range(n):
        if k % q["key"] == 0 and keys[k // q["key"]] != at:
            raise Lmv2Error("LMV2 key table, frame %d" % k)
        (ln,) = struct.unpack_from("<I", d, at)
        if ln > q["max_rec"]:
            raise Lmv2Error("LMV2 record %d > max_rec" % k)
        idx = zlib.decompress(d[at + 4:at + 4 + ln], -15)
        at += 4 + ln
        if len(idx) != w * h:
            raise Lmv2Error("LMV2 frame %d size" % k)
        if k % q["key"]:
            idx = _xor(idx, prev)
        if max(idx) >= q["n_pal"]:
            raise Lmv2Error("LMV2 frame %d index" % k)
        prev = idx
        out += _put([pal[i] for i in idx], pix)
    if at != len(d):
        raise Lmv2Error("LMV2 size")
    return bytes(out)


def psnr(a, b):
    """PSNR (dB, 8 bit channels) between two LMV1 clips of one shape; 99 = equal"""
    _, _, pix, _, fa = _frames(a)
    fb = _frames(b)[4]
    se = n = 0
    for x, y in zip(fa, fb):
        if x == y:
            n += 3 * len(x) // lmv.row_bytes(pix, 1)
            continue
        for c, e in zip(_pixels(x, pix), _pixels(y, pix)):
            se += sum((p - q) ** 2 for p, q in zip(_rgb8(c, pix), _rgb8(e, pix)))
            n += 3
    return 99.0 if se == 0 else 10 * __import__("math").log10(255 * 255 * n / se)


PSNR_MIN = 34.0  # ADR-0145 / D68 Q4: PD8 below this shows its palette (banding); measured 14/12 (compression-1.5.9.md)
READ_RATE = 200_000  # B/s the card's clip reader is assumed to sustain (lab card ~213 KB/s, commit eae7210e)


def bake2(src, codec="auto", key=KEY_DEFAULT, read_rate=READ_RATE):
    """(LMV2 bytes, info) of an LMV1 clip already baked to the box (lmv.bake). auto = D68 Q3 "prefer quality while the
    card reads in time": of the codecs whose stream (file bytes * fps / frames) fits read_rate, the higher PSNR (a tie:
    the smaller file); PD8 only at >= PSNR_MIN (Q4). So BC1 wins when it fits and is prettier, even over a PD8 >= 34 dB
    (lead 14/12). A lossless PD8 that fits is taken without trying BC1. Neither fits:
    the smaller file, info fits=False (lmv.bake_video then retries at a lower fps). pd8 / bc1: forced, no rule."""
    w, h, pix, fps, n = lmv.parse(src)
    info = {"raw": len(src), "frames": n, "fps": fps, "read_rate": read_rate}

    def rate(b):
        return len(b) * fps // n

    if codec != "bc1":
        pd = encode_pd8(src, key)
        info.update(pd8=len(pd), pd8_bps=rate(pd), pd8_psnr=round(psnr(src, decode(pd)), 1), pd8_max_rec=parse(pd)["max_rec"])
        if codec == "pd8" or (info["pd8_psnr"] == 99.0 and rate(pd) <= read_rate):
            return pd, dict(info, codec="pd8", fits=rate(pd) <= read_rate)
    bc = encode_bc1(src)
    info.update(bc1=len(bc), bc1_bps=rate(bc), bc1_psnr=round(psnr(src, decode(bc)), 1))
    if codec == "bc1":
        return bc, dict(info, codec="bc1", fits=rate(bc) <= read_rate)
    pd_ok = info["pd8_psnr"] >= PSNR_MIN and rate(pd) <= read_rate
    bc_ok = rate(bc) <= read_rate
    if pd_ok and (not bc_ok or (info["pd8_psnr"], -len(pd)) >= (info["bc1_psnr"], -len(bc))):
        return pd, dict(info, codec="pd8", fits=True)
    if bc_ok:
        return bc, dict(info, codec="bc1", fits=True)
    return (pd, dict(info, codec="pd8", fits=False)) if len(pd) <= len(bc) else (bc, dict(info, codec="bc1", fits=False))


if __name__ == "__main__":
    if len(sys.argv) >= 3:  # lmv2.py in.lmv out.lmv2 [auto|pd8|bc1] [key]
        o, i = bake2(open(sys.argv[1], "rb").read(), *(sys.argv[3:4] or ["auto"]), *map(int, sys.argv[4:5]))
        open(sys.argv[2], "wb").write(o)
        print(i)
        sys.exit(0)
    # self-check: lossless round trip (<= 256 colours), key table, quantised clip, BC1 fixed size and decoder formula
    import random
    rnd = random.Random(159)
    for pix in (lmv.PIX_RGB565, lmv.PIX_RGB888):
        fr = [[[((x + k) % 7 * 36, y * 30, (x * y + k) % 5 * 60) for x in range(10)] for y in range(6)] for k in range(9)]
        src = lmv.make(10, 6, pix, 30, fr)
        pd = encode_pd8(src, key=4)
        q = parse(pd)
        assert (q["codec"], q["frames"], q["key"]) == (CODEC_PD8, 9, 4) and q["n_pal"] <= 256
        assert decode(pd) == src and psnr(src, decode(pd)) == 99.0
        assert bake2(src)[1]["codec"] == "pd8" and "bc1" not in bake2(src)[1]  # lossless and fits: BC1 not tried
        assert bake2(src, read_rate=1)[1]["fits"] is False  # nothing fits: the smaller file, flagged
        noisy = lmv.make(40, 24, pix, 30, [[[(rnd.randrange(256), rnd.randrange(256), rnd.randrange(256))
                                           for x in range(40)] for y in range(24)] for k in range(3)])
        pd = encode_pd8(noisy)
        assert parse(pd)["n_pal"] == 256 and 15 < psnr(noisy, decode(pd)) < 99
        assert parse(pd)["max_rec"] <= 40 * 24 + 69  # noise: stored blocks, never above the index frame + a few bytes
        bc = encode_bc1(src)
        assert len(bc) == HDR + 9 * 3 * 2 * 8 and parse(bc)["codec"] == CODEC_BC1
        assert lmv.parse(decode(bc)) == lmv.parse(src) and psnr(src, decode(bc)) > 12
        flat = lmv.make(8, 8, pix, 30, [[[(200, 100, 50)] * 8] * 8])
        back = decode(encode_bc1(flat))  # one colour per block: exact in RGB565, the 565 end point in RGB888
        assert back == flat if pix == lmv.PIX_RGB565 else psnr(flat, back) > 40
        assert bake2(noisy)[1]["codec"] == "bc1"  # PD8 under PSNR_MIN (Q4)
        nq = bake2(noisy, read_rate=bake2(noisy)[1]["bc1_bps"] - 1)[1]
        assert nq["fits"] is False and nq["codec"] == ("pd8" if nq["pd8"] <= nq["bc1"] else "bc1")
        for bad in (pd[:40], b"LMV1" + pd[4:], pd[:10] + b"\x09" + pd[11:], pd[:-1]):
            try:
                decode(bad)
                raise SystemExit("bad file accepted")
            except (Lmv2Error, zlib.error, struct.error):
                pass
    print("lmv2.py self-check ok")
