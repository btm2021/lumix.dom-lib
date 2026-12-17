"""lmz.py: the LMZ1 container of baked files (flux 1.5.9, firmware ADR-0145 section 2). Standard library only.

LMZ1 (little endian), 16 B header then one raw DEFLATE stream (RFC 1951) of the whole file F:
  0 "LMZ1" | 4 u32 raw_size (size of F) | 8 u8 method 1 (DEFLATE) | 9 u8 0 | 10 u16 0 | 12 u32 0 | 16 the stream
A container, not a content: the name, id, size, crc of the ext table, the LMA1 crc and dp_check are those of F, so a
.pdp is the same bytes wrapped or not and a package may mix wrapped and raw files. No check field is added. LMV2 is not
wrapped (already compressed). The stream is zlib.compress(F, 9) without its 2 B header and Adler-32 (pdom-ts zdeflate.ts
gives the same bytes); the card only inflates (ROM tinfl), so another baker's stream is as good.

    python3 -I lmz.py wrap IN OUT | unwrap IN OUT | info FILE...     (no argument: self-check)"""
import struct
import sys
import zlib

MAGIC = b"LMZ1"
HDR = 16
METHOD_DEFLATE = 1


class LmzError(Exception):
    pass


def wrap(raw):
    """F -> LMZ1(F)"""
    return MAGIC + struct.pack("<IBBHI", len(raw), METHOD_DEFLATE, 0, 0, 0) + zlib.compress(raw, 9)[2:-4]


WRAP_NUM, WRAP_DEN = 3, 4  # wrap only when Z <= 3/4 F: break-even against a card reading 300 KB/s (ADR-0146 section 4)


def pick(raw):
    """what a baker writes: LMZ1(F) when Z <= 3/4 F (the break-even, not "smaller is wrapped"), else F itself"""
    z = wrap(raw)
    return z if len(z) * WRAP_DEN <= len(raw) * WRAP_NUM else raw


def is_lmz(d):
    return d[:4] == MAGIC


def raw_size(d):
    """size of F (checked header), the "already have it" compare of the card"""
    if len(d) < HDR or not is_lmz(d):
        raise LmzError("not an LMZ1 file")
    n, m, z0, z1, z2 = struct.unpack_from("<IBBHI", d, 4)
    if m != METHOD_DEFLATE or z0 or z1 or z2:
        raise LmzError("LMZ1 header (method %d)" % m)
    return n


def unwrap(d, max_size=None):
    """LMZ1(F) -> F; the stream must end exactly at the end of the file and give exactly raw_size bytes"""
    n = raw_size(d)
    if max_size is not None and n > max_size:
        raise LmzError("LMZ1 raw_size %d > %d" % (n, max_size))
    z = zlib.decompressobj(-15)
    try:
        f = z.decompress(d[HDR:], n + 1)
    except zlib.error as ex:
        raise LmzError("LMZ1 stream: %s" % ex)
    if len(f) != n or not z.eof or z.unused_data or z.unconsumed_tail:
        raise LmzError("LMZ1 stream: %d bytes, raw_size %d%s" % (len(f), n, "" if z.eof else ", no end"))
    return f


def open_any(d):
    """F whether d is F or LMZ1(F)"""
    return unwrap(d) if is_lmz(d) else d


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] in (["wrap"], ["unwrap"]) and len(a) == 3:
        d = open(a[1], "rb").read()
        open(a[2], "wb").write(wrap(d) if a[0] == "wrap" else unwrap(d))
        sys.exit(0)
    if a[:1] == ["info"]:
        for p in a[1:]:
            d = open(p, "rb").read()
            print("%s: %s" % (p, "LMZ1 %d -> %d B" % (len(d), len(unwrap(d))) if is_lmz(d) else "raw %d B" % len(d)))
        sys.exit(0)
    if a:
        print(__doc__)
        sys.exit(2)
    # self-check: round trip, pick, every corruption refused with LmzError only (random mutation fuzz)
    import random
    rnd = random.Random(159)
    for raw in (b"", b"x", bytes(5000), bytes(rnd.randrange(256) for _ in range(3000)), b"LMA1" + bytes(range(256)) * 40):
        z = wrap(raw)
        assert unwrap(z) == raw and raw_size(z) == len(raw) and open_any(z) == raw and open_any(raw) == raw
        p = pick(raw)
        assert p == (z if len(z) * 4 <= len(raw) * 3 else raw) and open_any(p) == raw
    z = wrap(b"LMA1" + bytes(range(256)) * 40)
    for bad in (z[:-1], z + b"\0", z[:4] + struct.pack("<I", 1) + z[8:], z[:4] + struct.pack("<I", 1 << 20) + z[8:],
                z[:8] + b"\2" + z[9:], z[:12] + b"\1" + z[13:], b"LMZ1", b"LMZ0" + z[4:]):
        try:
            unwrap(bad)
            raise SystemExit("bad LMZ1 accepted")
        except LmzError:
            pass
    try:
        unwrap(z, max_size=100)
        raise SystemExit("max_size not enforced")
    except LmzError:
        pass
    # the 3/4 threshold, both sides: random head + zero tail, the tail grows until the container crosses 3/4 of F
    head = bytes(rnd.randrange(256) for _ in range(400))
    prev = None
    for k in range(4000):
        f = head + bytes(k)
        w = wrap(f)
        want = 4 * len(w) <= 3 * len(f)
        assert pick(f) == (w if want else f), "pick at tail %d" % k
        if want and prev is not None and not prev:  # first size that wraps; the one before it (Z > 3/4 F) stayed raw
            assert 4 * (len(w) + 0) <= 3 * len(f) and pick(head + bytes(k - 1)) == head + bytes(k - 1)
            break
        prev = want
    else:
        raise SystemExit("the 3/4 threshold never crossed")
    assert pick(head) == head  # 400 random bytes: Z > F
    ok = 0
    for _ in range(3000):
        m = bytearray(z)
        for _ in range(rnd.randrange(1, 4)):
            m[rnd.randrange(len(m))] = rnd.randrange(256)
        if rnd.randrange(4) == 0:
            del m[rnd.randrange(HDR, len(m)):]
        try:
            unwrap(bytes(m))
            ok += 1
        except LmzError:
            pass
    print("lmz.py self-check ok (fuzz: 3000 mutations, %d still inflate to raw_size)" % ok)
