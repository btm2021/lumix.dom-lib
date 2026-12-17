"""fonts.py: the real Lumix fonts (Lumix Pixel 8 / 16 with Vietnamese) for v2 GLYPH layers, read from the v1 runtime.

v1font.c (built here with the v1 runtime's own sources, read only) dumps the glyph tables of runtime/src/rt_font_vi.c
and resolves a string the way v1 lays it out (combining marks composed, tone/modifier fallback, fallback box). So the
glyph pixels, the advances and the glyph chosen for every character are v1's by construction.

v2 atlas glyph = one cell per v1 glyph: columns [pen - L, pen - L + w) where L = the font's largest negative `left`
(1 for pixel8, 2 for pixel16: a few capital letters with a tone mark lean left of the pen), rows [r0, r1) = the rows
any glyph of the font uses. Code point = the v1 glyph's code point (fallback box = 0, the lowest, so it is also v2's
fallback). A text layer therefore draws pen origin - L, row origin + r0: the compiler adds -L and +r0 to X / Y."""
import os
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
RT = os.path.join(REPO, "runtime")
SRC = [os.path.join(HERE, "v1font.c"), os.path.join(RT, "src", "rt_font.c"), os.path.join(RT, "src", "rt_font_vi.c"),
       os.path.join(RT, "src", "rt.c"), os.path.join(RT, "include", "rt.h")]
FONT_IDS = {1: "pixel8", 2: "pixel16"}
FONT_NAMES = {0: "5x7", 1: "pixel8", 2: "pixel16"}


class FontError(Exception):
    pass


def vi_letters():
    """[(code point, base letter)] of the precomposed Vietnamese letters (a e i o u y with tone / modifier marks, đ Đ)"""
    import unicodedata
    marks = {0x300, 0x301, 0x303, 0x309, 0x323, 0x302, 0x306, 0x31B}
    out = []
    for cp in list(range(0xC0, 0x1B1)) + list(range(0x1EA0, 0x1EFA)):
        d = unicodedata.normalize("NFD", chr(cp))
        b = "D" if cp == 0x110 else "d" if cp == 0x111 else d[0]
        if (cp in (0x110, 0x111) or (len(d) > 1 and all(ord(m) in marks for m in d[1:]))) and b.lower() in "aeiouyd":
            out.append((cp, b))
    return out


def tool(build_dir):
    exe = os.path.join(build_dir, "v1font")
    newest = max(os.path.getmtime(s) for s in SRC)
    if os.path.exists(exe) and os.path.getmtime(exe) >= newest:
        return exe
    os.makedirs(build_dir, exist_ok=True)
    cmd = ["gcc", "-std=c11", "-O2", "-w", "-I" + os.path.join(RT, "include"), "-I" + os.path.join(REPO, "include"),
           "-I" + os.path.join(RT, "src"), "-o", exe + ".tmp", SRC[0], SRC[1], SRC[2]]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        raise FontError("v1font build failed:\n" + r.stderr[-2000:])
    os.replace(exe + ".tmp", exe)
    return exe


class Font5x7:
    """The runtime's built-in font (rt_font.c rt_font5x7: 95 glyphs, 5x7 in a 6x8 cell), font id 0, with V1Font's
    interface. A character outside it: Vietnamese letters use their base letter, anything else '?' (rt.c glyph_for);
    the lowest code point (1) is that '?', so a live text slot falls back the same way at run time."""
    fid, L, r0, r1, base, line_h, max_adv, font_max_adv = 0, 0, 0, 7, 7, 8, 6, 6

    def __init__(self):
        import re
        import unicodedata
        src = open(os.path.join(RT, "src", "rt_font.c")).read()
        body = src.split("rt_font5x7[95][7] = {", 1)[1].split("};", 1)[0]
        rows = [[int(x, 16) for x in re.findall(r"0x[0-9A-Fa-f]+", r)] for r in re.findall(r"\{([^}]*)\}", body)]
        assert len(rows) == 95 and all(len(r) == 7 for r in rows)

        def cov(i):
            return [255 if (rows[i][r] >> (4 - c)) & 1 else 0 for r in range(7) for c in range(5)]
        self.g = [(0x20 + i, 5, 6, cov(i)) for i in range(95)]
        self.g.append((1, 5, 6, cov(ord("?") - 0x20)))  # lowest code point = the fallback glyph
        for cp, b in vi_letters():
            self.g.append((cp, 5, 6, cov(ord(b) - 0x20)))
        self.ix = {g[0]: i for i, g in enumerate(self.g)}
        self._pdp = None

    def resolve(self, text):
        return [self.ix.get(ord(ch), self.ix[1]) for ch in text]

    def width(self, idx):
        return 6 * len(idx)

    def pdp_font(self, P):
        if self._pdp is None:
            self._pdp = P.Font(7, list(self.g))
        return self._pdp

    def chars(self, idx):
        return "".join(chr(self.g[i][0]) for i in idx)

    def coverage(self, idx, x_from, x_to):
        w = x_to - x_from
        cov = [0] * (w * 7)
        for k, i in enumerate(idx):
            for p, v in enumerate(self.g[i][3]):
                x = 6 * k + p % 5 - x_from
                if v and 0 <= x < w:
                    cov[(p // 5) * w + x] = 255
        return cov


class V1Font:
    """One v1 font: glyph records (index -> cp, left, top, w, h, adv, rows) and the v2 cell geometry."""

    def __init__(self, exe, fid):
        if fid not in FONT_IDS:
            raise FontError("font %d (5x7) has no v2 lowering (only pixel8 / pixel16)" % fid)
        self.exe, self.fid = exe, fid
        out = subprocess.run([exe, "font", str(fid)], capture_output=True, text=True, check=True).stdout.split("\n")
        _, lh, count, madv = out[0].split()
        self.line_h, self.count, self.font_max_adv = int(lh), int(count), int(madv)
        self.g = []
        i = 1
        while i < len(out) and out[i].startswith("G"):
            _, idx, cp, left, top, w, h, adv = out[i].split()
            h = int(h)
            rows = out[i + 1:i + 1 + h]
            self.g.append(dict(cp=int(cp), left=int(left), top=int(top), w=int(w), h=h, adv=int(adv), rows=rows))
            i += 1 + h
        assert len(self.g) == self.count + 1
        self.L = max(0, max(-g["left"] for g in self.g))
        self.r0 = min(g["top"] for g in self.g if g["h"])
        self.r1 = max(g["top"] + g["h"] for g in self.g if g["h"])
        self.max_adv = max(g["adv"] for g in self.g)
        o = next(g for g in self.g if g["cp"] == 0x6F)
        self.base = o["top"] + o["h"]  # the row under the baseline (bottom of 'o'): dots below and descenders lie under it
        self._res = {}
        self._pdp = None

    def resolve(self, text):
        """v1 layout of a UTF-8 string -> list of glyph indices."""
        if not text:
            return []
        if text in self._res:
            return list(self._res[text])
        out = subprocess.run([self.exe, "text", str(self.fid), text.encode("utf-8").hex()], capture_output=True,
                             text=True)
        if out.returncode:
            raise FontError(out.stderr.strip())
        lines = out.stdout.split()
        self._res[text] = [int(x) for x in lines[2:]]
        return list(self._res[text])

    def width(self, idx):
        return sum(self.g[i]["adv"] for i in idx)

    def cell(self, i):
        """(cp, cell w, adv, coverage) of glyph i as a v2 atlas glyph"""
        g = self.g[i]
        L, r0, r1 = self.L, self.r0, self.r1
        cw = max(1, L + max(g["adv"], g["left"] + g["w"]))
        h = r1 - r0
        cov = [0] * (cw * h)
        for ry, row in enumerate(g["rows"]):
            y = g["top"] + ry - r0
            for rx, c in enumerate(row):
                if c == "1":
                    cov[y * cw + L + g["left"] + rx] = 255
        return g["cp"], cw, g["adv"], cov

    def pdp_font(self, P):
        """the builder's Font for this v1 font (one per program: the builder writes one shared atlas)"""
        if self._pdp is None:
            self._pdp = P.Font(self.r1 - self.r0, [self.cell(i) for i in range(len(self.g))])
        return self._pdp

    def chars(self, idx):
        """glyph indices -> the string of code points the v2 atlas knows (the builder lays it out from adv)"""
        return "".join(chr(self.g[i]["cp"]) for i in idx)

    def coverage(self, idx, x_from, x_to):
        """1-bit strip of the laid-out glyphs as v1 draws them (pen 0 = column 0), columns [x_from, x_to), rows
        [r0, r1): list (x_to - x_from) * (r1 - r0) of 0/255"""
        w, h = x_to - x_from, self.r1 - self.r0
        cov = [0] * (w * h)
        pen = 0
        for i in idx:
            g = self.g[i]
            for ry, row in enumerate(g["rows"]):
                y = g["top"] + ry - self.r0
                for rx, c in enumerate(row):
                    x = pen + g["left"] + rx - x_from
                    if c == "1" and 0 <= x < w:
                        cov[y * w + x] = 255
            pen += g["adv"]
        return cov


# live charset of a TTF font without unicode-range: ASCII, Vietnamese letters, these
LIVE_EXTRA = "°·–—‘’“”•…₫"
RANGE_MAX = 4096  # code points a unicode-range may span (the atlas holds every glyph of a live text's font)


class TtfFont:
    """A font of the scene's @font-face (TTF/OTF, e.g. Google Fonts, OFL) at one font-size, with V1Font's interface.
    Pillow / FreeType renders it: the font's own hinting, 8-bit coverage, so its atlas is ATLAS (COV8, anti-aliased).
    prepare.py makes it while laying out (text_px, line_h, missing); the compiler bakes the glyphs once (bake): every
    character of the static texts in this font + the live charset (unicode-range of the @font-face, default ASCII +
    Vietnamese letters + LIVE_EXTRA). Advance = FreeType's (hinted) advance rounded to a pixel; text NFC, one glyph per
    code point, no kerning (the card lays out by advance). Code point 0 = an outlined box: the fallback (lowest code
    point) of a character the font or the atlas lacks, at bake time and on the card. Rows: line top = baseline -
    ascent, line_h = ascent + descent (hhea); [r0, r1) = rows any baked glyph inks."""

    def __init__(self, path, size, ranges=()):
        try:
            from PIL import Image, ImageDraw, ImageFont
        except ImportError:
            raise ValueError("font TTF/OTF cần Pillow (pip install pillow)") from None
        try:
            self.font = ImageFont.truetype(path, size, layout_engine=ImageFont.Layout.BASIC)
        except OSError as ex:
            raise ValueError("không đọc được font %s: %s" % (os.path.basename(path), ex)) from None
        self.Image, self.Draw = Image, ImageDraw
        self.size, self.name, self.ranges = size, "%s %dpx" % (os.path.basename(path), size), list(ranges)
        if sum(hi - lo + 1 for lo, hi in self.ranges) > RANGE_MAX:
            raise ValueError("unicode-range quá %d ký tự (atlas của chữ động chứa mọi glyph)" % RANGE_MAX)
        asc, desc = self.font.getmetrics()
        self.ascent, self.line_h, self.base = asc, asc + desc, asc
        self._r = {}
        self._notdef = self._raster(chr(0x10FFFD))  # a plane-16 private use code point: no font maps it
        cap = max(1, -self.font.getbbox("H", anchor="ls")[1])
        bw = max(3, size // 2)
        box = [255 if x in (0, bw - 1) or y in (0, cap - 1) else 0 for y in range(cap) for x in range(bw)]
        self._box = (0, -cap, bw, cap, bytes(box), bw + max(1, size // 8))
        self.g = None

    def _raster(self, ch):
        """(left, top (rows from the baseline, up < 0), w, h, coverage bytes, advance) of one character"""
        if ch not in self._r:
            l, t, r, b = self.font.getbbox(ch, anchor="ls")
            w, h, cov = r - l, b - t, b""
            if w > 0 and h > 0:
                im = self.Image.new("L", (w, h))
                self.Draw.Draw(im).text((-l, -t), ch, font=self.font, fill=255, anchor="ls")
                cov = im.tobytes()
            else:
                l = t = w = h = 0
            self._r[ch] = (l, t, w, h, cov, int(self.font.getlength(ch) + 0.5))
        return self._r[ch]

    def has(self, ch):
        return ch.isspace() or self._raster(ch) != self._notdef

    def adv(self, ch):
        return self._raster(ch)[5] if self.has(ch) else self._box[5]

    def text_px(self, text):
        """width of one line as the card lays it out (sum of advances)"""
        import unicodedata
        return sum(self.adv(c) for c in unicodedata.normalize("NFC", text))

    def missing(self, text):
        import unicodedata
        return sorted(set(c for c in unicodedata.normalize("NFC", text) if not self.has(c)))

    def charset(self):
        if self.ranges:
            return set(chr(c) for lo, hi in self.ranges for c in range(max(lo, 0x20), hi + 1))
        return set(chr(c) for c in range(0x20, 0x7F)) | set(chr(cp) for cp, _ in vi_letters()) | set(LIVE_EXTRA)

    def bake(self, texts):
        """the glyph set (charset + the characters of texts), once: self.g, L, r0, r1, max_adv"""
        if self.g is not None:
            return
        import unicodedata
        chars = self.charset() | set(unicodedata.normalize("NFC", "".join(texts)))
        rs = [(0,) + self._box] + [(ord(c),) + self._raster(c) for c in sorted(chars) if ord(c) and self.has(c)]
        self.g = [dict(cp=cp, left=l, top=self.ascent + t, w=w, h=h, cov=cov, adv=a) for cp, l, t, w, h, cov, a in rs]
        self.ix = {g["cp"]: i for i, g in enumerate(self.g)}
        ink = [g for g in self.g if g["h"]]
        self.L = max(0, max(-g["left"] for g in self.g))
        self.r0 = min(g["top"] for g in ink)
        self.r1 = max(g["top"] + g["h"] for g in ink)
        self.max_adv = self.font_max_adv = max(g["adv"] for g in self.g)
        for g in self.g:
            if self.L + max(g["adv"], g["left"] + g["w"]) > 255 or g["adv"] > 255:
                raise ValueError("glyph U+%04X rộng quá 255 px (font-size nhỏ hơn)" % g["cp"])
        self._pdp = None

    def resolve(self, text):
        import unicodedata
        return [self.ix.get(ord(c), 0) for c in unicodedata.normalize("NFC", text)]

    def width(self, idx):
        return sum(self.g[i]["adv"] for i in idx)

    def cell(self, i):
        g, L = self.g[i], self.L
        cw, h = max(1, L + max(g["adv"], g["left"] + g["w"])), self.r1 - self.r0
        cov = [0] * (cw * h)
        for y in range(g["h"]):
            row = (g["top"] + y - self.r0) * cw + L + g["left"]
            cov[row:row + g["w"]] = g["cov"][y * g["w"]:(y + 1) * g["w"]]
        return g["cp"], cw, g["adv"], cov

    def pdp_font(self, P):
        if self._pdp is None:
            self._pdp = P.Font(self.r1 - self.r0, [self.cell(i) for i in range(len(self.g))])
        return self._pdp

    def chars(self, idx):
        return "".join(chr(self.g[i]["cp"]) for i in idx)

    def coverage(self, idx, x_from, x_to):
        """coverage strip (0..255) of the laid-out glyphs, columns [x_from, x_to), rows [r0, r1)"""
        w, h = x_to - x_from, self.r1 - self.r0
        cov = [0] * (w * h)
        pen = 0
        for i in idx:
            g = self.g[i]
            for y in range(g["h"]):
                for x in range(g["w"]):
                    v, px = g["cov"][y * g["w"] + x], pen + g["left"] + x - x_from
                    if v and 0 <= px < w:
                        k = (g["top"] + y - self.r0) * w + px
                        cov[k] = max(cov[k], v)
            pen += g["adv"]
        return cov
