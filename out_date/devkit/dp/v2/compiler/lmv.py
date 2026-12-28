"""lmv.py: the <video> baker of compiler v3 (ADR-0141 section 3b): a source clip -> an LMV1 file the size of the box.

LMV1 (ADR-0105, unchanged): 32-byte header "LMV1", u16 w, u16 h, u8 pix, u8 fps, u16 0, u32 frames, 16 zero bytes, then
frames x h rows of pix (LMX_RTC_PIX_RGB565 = 1: u16 LE RRRRRGGG GGGBBBBB; LMX_RTC_PIX_RGB888 = 2: R, G, B). Source: an
LMV1 clip of any size in pix 1 or 2 (<assets>/<src>.lmv). Output: w x h = the element box, fit (nearest, pixel centres;
contain / none: black bars), pix RGB565 for boards <= 6 bit (M0: 30 fps fits the card's read budget), RGB888 above, fps =
the element's or the source's clamped to 30, frames picked from the source by time. Same input, same bytes.
bake_video picks the file format: LMV1 (fmt 1) or LMV2 (fmt 2, ADR-0145: lmv2.bake2 picks PD8 / BC1); with LMV2 and no fps
on the element the source fps (<= 60) is kept when the chosen stream fits the read rate, else the 30 fps cap applies."""
import os
import struct
import sys
from fractions import Fraction

MAGIC = b"LMV1"
HDR = 32
PIX_RGB565, PIX_RGB888 = 1, 2
FIT_NONE, FIT_COVER, FIT_CONTAIN, FIT_FILL = range(4)  # prepare.py FITS order
FPS_DEFAULT_MAX = 30


class LmvError(Exception):
    pass


def row_bytes(pix, w):
    return {PIX_RGB565: 2 * w, PIX_RGB888: 3 * w}[pix]


def parse(d):
    """(w, h, pix, fps, frames) of an LMV1 file, checked like the card (lumixos_clip_parse)"""
    if len(d) < HDR or d[:4] != MAGIC:
        raise LmvError("not an LMV1 file")
    w, h, pix, fps, z, n = struct.unpack_from("<HHBBHI", d, 4)
    if pix not in (PIX_RGB565, PIX_RGB888):
        raise LmvError("pix %d: only RGB565 (1) / RGB888 (2) sources" % pix)
    if not (w and h and 1 <= fps <= 60 and n and z == 0 and not any(d[16:HDR])):
        raise LmvError("LMV1 header")
    if len(d) != HDR + n * h * row_bytes(pix, w):
        raise LmvError("LMV1 size %d, expected %d" % (len(d), HDR + n * h * row_bytes(pix, w)))
    return w, h, pix, fps, n


def _rgb_rows(d, w, h, pix, k):
    """frame k as h rows of w (r, g, b)"""
    rb = row_bytes(pix, w)
    base = HDR + k * h * rb
    rows = []
    for y in range(h):
        r = d[base + y * rb:base + (y + 1) * rb]
        if pix == PIX_RGB888:
            rows.append([(r[3 * x], r[3 * x + 1], r[3 * x + 2]) for x in range(w)])
        else:
            px = []
            for x in range(w):
                v = r[2 * x] | r[2 * x + 1] << 8
                r5, g6, b5 = v >> 11, (v >> 5) & 63, v & 31
                px.append(((r5 << 3) | (r5 >> 2), (g6 << 2) | (g6 >> 4), (b5 << 3) | (b5 >> 2)))
            rows.append(px)
    return rows


def _axis(n_dst, n_src, fit_off, fit_len, src_off, src_len):
    """source index per destination index: dst [fit_off, fit_off + fit_len) samples src [src_off, src_off + src_len)
    at pixel centres; outside -> -1"""
    out = []
    for i in range(n_dst):
        j = i - fit_off
        if 0 <= j < fit_len:
            s = int(src_off + (2 * j + 1) * Fraction(src_len) / (2 * fit_len))
            out.append(min(n_src - 1, s) if s >= 0 else -1)
        else:
            out.append(-1)
    return out


def maps(w, h, sw, sh, fit):
    """(column map, row map) of a fit"""
    if fit == FIT_FILL:
        return _axis(w, sw, 0, w, 0, sw), _axis(h, sh, 0, h, 0, sh)
    if fit == FIT_NONE:  # 1:1 from the top-left, cut by the box
        return [x if x < sw else -1 for x in range(w)], [y if y < sh else -1 for y in range(h)]
    sc = (max if fit == FIT_COVER else min)(Fraction(w, sw), Fraction(h, sh))
    if fit == FIT_COVER:  # the box filled, the source cut in the middle
        cw, ch = Fraction(w) / sc, Fraction(h) / sc
        return _axis(w, sw, 0, w, (sw - cw) / 2, cw), _axis(h, sh, 0, h, (sh - ch) / 2, ch)
    bw, bh = max(1, int(sw * sc)), max(1, int(sh * sc))  # contain: the source whole, bars
    return _axis(w, sw, (w - bw) // 2, bw, 0, sw), _axis(h, sh, (h - bh) // 2, bh, 0, sh)


def bake(src, w, h, fit, bits, fps=0):
    """LMV1 bytes of the box (w, h) from the source clip bytes"""
    sw, sh, spix, sfps, sn = parse(src)
    pix = PIX_RGB565 if bits <= 6 else PIX_RGB888
    ofps = fps or min(sfps, FPS_DEFAULT_MAX)
    n = max(1, sn * ofps // sfps)
    pick = [min(sn - 1, k * sfps // ofps) for k in range(n)]
    cm, rm = maps(w, h, sw, sh, fit)
    out = bytearray(MAGIC + struct.pack("<HHBBHI", w, h, pix, ofps, 0, n) + bytes(16))
    same = (sw, sh, spix) == (w, h, pix) and cm == list(range(w)) and rm == list(range(h))
    srb = row_bytes(spix, sw)
    for k in pick:
        if same:  # already the box's size and pix: the frame as it is
            out += src[HDR + k * sh * srb:HDR + (k + 1) * sh * srb]
            continue
        rows = _rgb_rows(src, sw, sh, spix, k)
        for y in range(h):
            sy = rm[y]
            for x in range(w):
                r, g, b = rows[sy][cm[x]] if sy >= 0 and cm[x] >= 0 else (0, 0, 0)
                if pix == PIX_RGB888:
                    out += bytes((r, g, b))
                else:
                    v = (r * 31 + 127) // 255 << 11 | (g * 63 + 127) // 255 << 5 | (b * 31 + 127) // 255
                    out += struct.pack("<H", v)
    return bytes(out)


def bake_video(src, w, h, fit, bits, fps=0, fmt=1, codec="auto", read_rate=None):
    """(file bytes, info) of a <video> box: LMV1 (fmt 1) or LMV2 (fmt 2, codec auto | pd8 | bc1 at read_rate B/s)"""
    if fmt == 1:
        return bake(src, w, h, fit, bits, fps), dict(lmv=1, fps=fps or min(parse(src)[3], FPS_DEFAULT_MAX))
    if fmt != 2:
        raise LmvError("--lmv %s: 1 or 2" % fmt)
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # python3 -I drops the script's directory
    import lmv2  # only LMV2 bakes need the encoder
    sfps = parse(src)[3]
    out = info = None
    for f in [fps] if fps else sorted({sfps, min(sfps, FPS_DEFAULT_MAX)}, reverse=True):
        out, info = lmv2.bake2(bake(src, w, h, fit, bits, f), codec, read_rate=read_rate or lmv2.READ_RATE)
        if info["fits"]:
            break
    return out, dict(info, lmv=2)


def make(w, h, pix, fps, frames):
    """an LMV1 clip from frames [rows of (r, g, b)] (tests, probes)"""
    out = bytearray(MAGIC + struct.pack("<HHBBHI", w, h, pix, fps, 0, len(frames)) + bytes(16))
    for f in frames:
        for row in f:
            for r, g, b in row:
                out += bytes((r, g, b)) if pix == PIX_RGB888 else struct.pack("<H", r >> 3 << 11 | g >> 2 << 5 | b >> 3)
    return bytes(out)


if __name__ == "__main__":  # self-check: identity, decimation, the four fits, the size rule of the card
    import itertools
    fr = [[[(x * 40, y * 50, k * 60) for x in range(6)] for y in range(4)] for k in range(4)]
    src = make(6, 4, PIX_RGB888, 20, fr)
    assert parse(src) == (6, 4, PIX_RGB888, 20, 4)
    assert bake(src, 6, 4, FIT_COVER, 8) == src  # same size, pix, fps <= 30: unchanged
    half = bake(src, 6, 4, FIT_FILL, 8, fps=10)
    assert parse(half)[3:] == (10, 2) and half[HDR:] == src[HDR:HDR + 72] + src[HDR + 144:HDR + 216]
    assert maps(4, 4, 8, 4, FIT_COVER) == ([2, 3, 4, 5], [0, 1, 2, 3])
    assert maps(4, 4, 8, 4, FIT_CONTAIN) == ([1, 3, 5, 7], [-1, 1, 3, -1])
    assert maps(4, 4, 8, 4, FIT_FILL) == ([1, 3, 5, 7], [0, 1, 2, 3])
    assert maps(4, 4, 2, 2, FIT_NONE) == ([0, 1, -1, -1], [0, 1, -1, -1])
    for w, h, fit, bits in itertools.product((3, 8), (2, 5), range(4), (6, 8)):
        o = bake(src, w, h, fit, bits)
        assert parse(o)[:3] == (w, h, PIX_RGB565 if bits <= 6 else PIX_RGB888)
    s60 = make(6, 4, PIX_RGB888, 60, fr * 3)  # 12 frames at 60 fps
    assert bake_video(s60, 6, 4, FIT_FILL, 8)[1]["fps"] == 30  # LMV1: the 30 fps cap
    v, q = bake_video(s60, 6, 4, FIT_FILL, 8, fmt=2)
    assert v[:4] == b"LMV2" and q["fps"] == 60 and q["fits"]  # LMV2 that fits: the source fps
    v, q = bake_video(s60, 6, 4, FIT_FILL, 8, fmt=2, read_rate=500)
    assert q["fps"] == 30 and not q["fits"]  # too slow a card even at 30 fps: capped, flagged
    print("lmv.py self-check ok")
