"""qr.py: QR Code model 2 encoder for prepare.py's static <qr> (docs/08 section 6). Standard library only.

Versions 1..6 (no version-information block), error correction L or M, alphanumeric mode when every character
is in the QR alphanumeric set (digits, A-Z, space, $%*+-./:), else byte mode (UTF-8). The 8 masks are scored with
the 4 penalty rules of ISO/IEC 18004 and the lowest wins (first on a tie). rects() turns the matrix into few
rectangles of dark modules (row runs merged downwards): those become kind-1 rect records, no format change.
"""

ALNUM = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"
# version -> level -> (EC codewords per block, data codewords of each block)
BLOCKS = {
    1: {"L": (7, [19]), "M": (10, [16])},
    2: {"L": (10, [34]), "M": (16, [28])},
    3: {"L": (15, [55]), "M": (26, [44])},
    4: {"L": (20, [80]), "M": (18, [32, 32])},
    5: {"L": (26, [108]), "M": (24, [43, 43])},
    6: {"L": (18, [68, 68]), "M": (16, [27, 27, 27, 27])},
}
FORMAT_BITS = {"L": 1, "M": 0}

EXP, LOG = [0] * 512, [0] * 256
_x = 1
for _i in range(255):
    EXP[_i] = EXP[_i + 255] = _x
    LOG[_x] = _i
    _x = (_x << 1) ^ (0x11D if _x & 0x80 else 0)


def rs_ec(data, n):
    """Reed-Solomon remainder: n EC codewords of data (GF(256), polynomial 0x11D, generator roots a^0..a^(n-1))."""
    gen = [1]
    for i in range(n):
        gen = [(gen[j] if j < len(gen) else 0) ^ (EXP[LOG[gen[j - 1]] + i] if j and gen[j - 1] else 0)
               for j in range(len(gen) + 1)]
    rem = list(data) + [0] * n
    for i in range(len(data)):
        c = rem[i]
        if c:
            for j in range(1, n + 1):
                if gen[j]:
                    rem[i + j] ^= EXP[LOG[gen[j]] + LOG[c]]
    return rem[len(data):]


def codewords(value, level, err):
    """value -> (version, final codeword sequence). err(text) raises the caller's error."""
    alnum = all(ch in ALNUM for ch in value)
    raw = value.encode("utf-8")
    n = len(value) if alnum else len(raw)
    bits = [0, 0, 1, 0] if alnum else [0, 1, 0, 0]

    def put(v, k):
        bits.extend((v >> (k - 1 - i)) & 1 for i in range(k))

    put(n, 9 if alnum else 8)  # character count (versions 1..9)
    if alnum:
        for i in range(0, n - 1, 2):
            put(ALNUM.index(value[i]) * 45 + ALNUM.index(value[i + 1]), 11)
        if n % 2:
            put(ALNUM.index(value[-1]), 6)
    else:
        for b in raw:
            put(b, 8)
    for ver in range(1, 7):
        ec, blocks = BLOCKS[ver][level]
        cap = sum(blocks) * 8
        if len(bits) <= cap:
            break
    else:
        raise err(f"QR quá dài: {n} {'ký tự' if alnum else 'byte'} không vừa phiên bản 6-{level} (41x41)")
    bits += [0] * min(4, cap - len(bits))
    bits += [0] * (-len(bits) % 8)
    data = [int("".join(map(str, bits[i:i + 8])), 2) for i in range(0, len(bits), 8)]
    data += [0xEC, 0x11] * ((sum(blocks) - len(data)) // 2) + [0xEC] * ((sum(blocks) - len(data)) % 2)
    split, o = [], 0
    for k in blocks:
        split.append(data[o:o + k])
        o += k
    ecs = [rs_ec(b, ec) for b in split]
    out = [b[i] for i in range(max(blocks)) for b in split if i < len(b)]
    return ver, out + [e[i] for i in range(ec) for e in ecs]


MASKS = (lambda x, y: (x + y) % 2 == 0, lambda x, y: y % 2 == 0, lambda x, y: x % 3 == 0,
         lambda x, y: (x + y) % 3 == 0, lambda x, y: (x // 3 + y // 2) % 2 == 0,
         lambda x, y: x * y % 2 + x * y % 3 == 0, lambda x, y: (x * y % 2 + x * y % 3) % 2 == 0,
         lambda x, y: ((x + y) % 2 + x * y % 3) % 2 == 0)


def format_bits(level, mask):
    d = FORMAT_BITS[level] << 3 | mask
    r = d
    for _ in range(10):
        r = (r << 1) ^ ((r >> 9) * 0x537)
    return (d << 10 | r) ^ 0x5412


def penalty(m):
    n, p = len(m), 0
    lines = m + [list(c) for c in zip(*m)]
    for ln in lines:  # rule 1: runs of 5+ of one colour; rule 3: finder-like 1011101 with 4 light on one side
        run = 1
        for i in range(1, n + 1):
            if i < n and ln[i] == ln[i - 1]:
                run += 1
            else:
                p += run - 2 if run >= 5 else 0
                run = 1
        s = "".join("1" if v else "0" for v in ln)
        p += 40 * sum(s.startswith(pat, i) for i in range(n) for pat in ("10111010000", "00001011101"))
    p += 3 * sum(m[y][x] == m[y][x + 1] == m[y + 1][x] == m[y + 1][x + 1] for y in range(n - 1) for x in range(n - 1))
    dark = sum(map(sum, m))
    return p + abs(dark * 20 - n * n * 10) // (n * n) * 10


def matrix(value, level, err):
    """value -> square list of rows, True = dark module."""
    ver, cw = codewords(value, level, err)
    n = 17 + 4 * ver
    m = [[False] * n for _ in range(n)]
    fn = [[False] * n for _ in range(n)]

    def setf(x, y, v):
        m[y][x], fn[y][x] = v, True

    for i in range(n):  # timing
        setf(6, i, i % 2 == 0)
        setf(i, 6, i % 2 == 0)
    for cx, cy in ((3, 3), (n - 4, 3), (3, n - 4)):  # finders with separators
        for dy in range(-4, 5):
            for dx in range(-4, 5):
                x, y = cx + dx, cy + dy
                if 0 <= x < n and 0 <= y < n:
                    d = max(abs(dx), abs(dy))
                    setf(x, y, d not in (2, 4))
    if ver > 1:  # one alignment pattern (versions 2..6)
        c = n - 7
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                setf(c + dx, c + dy, max(abs(dx), abs(dy)) != 1)
    for i in range(9):  # format areas reserved (written per mask); (8, 6) and (6, 8) stay timing
        if i != 6:
            setf(8, i, False)
            setf(i, 8, False)
        setf(n - 1 - i, 8, False) if i < 8 else None
        setf(8, n - 1 - i, False) if i < 8 else None
    setf(8, n - 8, True)  # dark module
    i, total = 0, len(cw) * 8
    for right in list(range(n - 1, 7, -2)) + [5, 3, 1]:  # column pairs right to left, skipping timing column 6
        for vert in range(n):
            for j in range(2):
                x = right - j
                y = n - 1 - vert if (right + 1) & 2 == 0 else vert
                if not fn[y][x] and i < total:
                    m[y][x] = bool(cw[i >> 3] >> (7 - (i & 7)) & 1)
                    i += 1
    best = None
    for k, f in enumerate(MASKS):
        t = [[m[y][x] ^ (not fn[y][x] and f(x, y)) for x in range(n)] for y in range(n)]
        bits = format_bits(level, k)
        b = [bool(bits >> i & 1) for i in range(15)]
        for i in range(6):
            t[i][8] = b[i]
        t[7][8], t[8][8], t[8][7] = b[6], b[7], b[8]
        for i in range(9, 15):
            t[8][14 - i] = b[i]
        for i in range(8):
            t[8][n - 1 - i] = b[i]
        for i in range(8, 15):
            t[n - 15 + i][8] = b[i]
        t[n - 8][8] = True
        score = penalty(t)
        if best is None or score < best[0]:
            best = (score, t)
    return best[1]


def rects(m):
    """Dark modules as rectangles (x, y, w, h) in module units: row runs, a run merged into the identical run on
    the rows below it."""
    n, out, open_ = len(m), [], {}
    for y in range(n + 1):
        runs, x = [], 0
        while y < n and x < n:
            if m[y][x]:
                x0 = x
                while x < n and m[y][x]:
                    x += 1
                runs.append((x0, x))
            x += 1
        nxt = {}
        for r in runs:
            nxt[r] = open_.pop(r, y)
        for (x0, x1), y0 in open_.items():
            out.append((x0, y0, x1 - x0, y - y0))
        open_ = nxt
    return sorted(out, key=lambda r: (r[1], r[0]))


if __name__ == "__main__":
    # published vectors: "HELLO WORLD" 1-M data and EC codewords (thonky.com QR tutorial), format strings (ISO table)
    v, cw = codewords("HELLO WORLD", "M", ValueError)
    assert v == 1 and cw[:16] == [32, 91, 11, 120, 209, 114, 220, 77, 67, 64, 236, 17, 236, 17, 236, 17], cw
    assert cw[16:] == [196, 35, 39, 119, 235, 215, 231, 226, 93, 23], cw[16:]
    assert format(format_bits("M", 0), "015b") == "101010000010010"
    assert format(format_bits("L", 4), "015b") == "110011000101111"
    assert format(format_bits("M", 7), "015b") == "100101010100000"
    m = matrix("HTTPS://QR.LUMIX.VN/B/7K2M9QXA0", "M", ValueError)
    assert len(m) == 25
    r = rects(m)
    assert sum(w * h for _, _, w, h in r) == sum(map(sum, m))
    print(f"qr: vectors ok; sample 25x25, {sum(map(sum, m))} dark modules, {len(r)} rects")
