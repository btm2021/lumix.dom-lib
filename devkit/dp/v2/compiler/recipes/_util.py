"""Shared helpers of the recipes: the v1 effects' integer maths (deff/include/deff_util.h, runtime/include/deff.h),
layer descriptions (LSpec, TextFx), parameter curves (Curve) and particle tables. Integers only: no float reaches
an emitted byte, no hash()/set order is used (recipes are deterministic on every host).

`pdp` is the builder of the runtime the compiler targets (dom2pdp.py --pdp-tools puts its directory first on
sys.path before importing the recipes)."""
import pdp as P  # noqa: E402

M32 = 0xFFFFFFFF


def deff_hash(a, b):
    h = ((a * 0x9E3779B1) & M32) ^ ((b + 0x7F4A7C15) & M32)
    h ^= h >> 16
    h = (h * 0x85EBCA6B) & M32
    h ^= h >> 13
    h = (h * 0xC2B2AE35) & M32
    h ^= h >> 16
    return h


_SIN = [0, 804, 1608, 2410, 3212, 4011, 4808, 5602, 6393, 7179, 7962, 8739, 9512, 10278, 11039, 11793,
        12539, 13279, 14010, 14732, 15446, 16151, 16846, 17530, 18204, 18868, 19519, 20159, 20787, 21403, 22005, 22594,
        23170, 23731, 24279, 24811, 25329, 25832, 26319, 26790, 27245, 27683, 28105, 28510, 28898, 29268, 29621, 29956,
        30273, 30571, 30852, 31113, 31356, 31580, 31785, 31971, 32137, 32285, 32412, 32521, 32609, 32678, 32728, 32757,
        32767]


def sin_q15(a16):
    a16 &= 0xFFFF
    quad = a16 >> 14
    a = a16 & 0x3FFF
    if quad & 1:
        a = 0x4000 - a
    idx, frac = a >> 8, a & 255
    s0, s1 = _SIN[idx], _SIN[min(idx + 1, 64)]
    v = s0 + (((s1 - s0) * frac) >> 8)
    return -v if quad >= 2 else v


def sin8(a16):
    return (sin_q15(a16 & 0xFFFF) + 32768) >> 8


def tri16(x):
    x &= 0xFFFF
    return x * 2 if x < 32768 else (65535 - x) * 2


def div255(x):
    return (x + 1 + (x >> 8)) >> 8


def rgb(r, g, b):
    return ((r & 255) << 16) | ((g & 255) << 8) | (b & 255)


def R(c):
    return (c >> 16) & 255


def G(c):
    return (c >> 8) & 255


def B(c):
    return c & 255


def lerp8(a, b, t):
    return div255(a * (255 - t) + b * t + 127)


def mix(a, b, t):
    t = min(t, 255)
    return rgb(lerp8(R(a), R(b), t), lerp8(G(a), G(b), t), lerp8(B(a), B(b), t))


def scale(c, s):
    if s >= 255:
        return c & 0xFFFFFF
    return rgb(div255(R(c) * s), div255(G(c) * s), div255(B(c) * s))


def hue(h16):
    h6 = (h16 & 0xFFFF) * 6
    seg, f = h6 >> 16, (h6 & 0xFFFF) >> 8
    return [rgb(255, f, 0), rgb(255 - f, 255, 0), rgb(0, 255, f), rgb(0, 255 - f, 255), rgb(f, 0, 255),
            rgb(255, 0, 255 - f)][min(seg, 5)]


def pal_at(cols, pos16, cyclic=True):
    n = len(cols)
    if n == 1:
        return cols[0]
    segs = n if cyclic else n - 1
    pos16 = pos16 & 0xFFFF if cyclic else min(pos16, 65535)
    sc = pos16 * segs
    i, f = sc >> 16, (sc & 0xFFFF) >> 8
    return mix(cols[i], cols[(i + 1) % n], f)


def ax_seed(seed, old_type):
    return deff_hash(seed & M32, (0xFA000000 + old_type) & M32)


SHARED_SEED = 0x4C4D5832  # one particle table per (effect, box size), shared by every instance of the scene


def shared(ctx, old_type):
    """(table seed, x offset): the table does not depend on the instance's seed, so identical instances (50 slides of
    snow) store one table; the instance's seed becomes a horizontal shift of the pattern (WRAP in the box)."""
    return ax_seed(SHARED_SEED, old_type), ctx.seed % max(1, ctx.w)


# ------------------------------------------------------------------ parameter curves (slide clock)
class Curve:
    """A parameter of a recipe layer as a function of the slide clock, resolved by the compiler for a slide of length
    L into fixed timeline pieces (all integer):
      const(v)                         v
      linear(v0, num, den)             v0 + floor(num * t / den): one piece over the slide
      periodic(fn, n, pnum, pden=1)    period p = pnum / pden ms; fn(t) (integer, period p) sampled at
                                       t_k = ceil(k * pnum / (n * pden)), linear in between (n pieces per period)
    The compiler unrolls them over the slide, or (a layer whose only motion is periodic curves of one integer
    period p) writes one period with loop_ms = p."""

    def __init__(self, kind, **kw):
        self.kind = kind
        self.__dict__.update(kw)

    @staticmethod
    def const(v):
        return Curve("const", v=int(v))

    @staticmethod
    def linear(v0, num, den):
        return Curve("linear", v0=int(v0), num=int(num), den=int(den))

    @staticmethod
    def periodic(fn, n, pnum, pden=1):
        return Curve("periodic", fn=fn, n=int(n), pnum=int(pnum), pden=int(pden))


class LSpec:
    """One v2 layer of a recipe, in the effect instance's coordinates (origin = instance box top-left).
    box: (x0, y0, x1, y1) local, None = the instance box. at: where the content's (0, 0) is (local), the compiler
    turns it into the X / Y params (plus the element's motion). params: constant params (K0.. etc.); curves:
    {param: Curve}; gain: Curve multiplied into the element's alpha (ALPHA = alpha * gain / 255); mask/mask_xy as in
    the builder (mask_xy relative to the box); cls 'photo' counts the asset as picture bytes."""

    def __init__(self, kind, blend=P.B_OVER, refs=(), flags=0, params=None, curves=None, box=None, at=(0, 0),
                 gain=None, mask=None, mask_xy=(0, 0), aux0=0, extra_bytes=None, cls="scene", name="", frame_ms=None):
        self.kind, self.blend, self.refs, self.flags = kind, blend, list(refs), flags
        self.params = dict(params or {})
        self.curves = dict(curves or {})
        self.box, self.at, self.gain = box, at, gain
        self.mask, self.mask_xy, self.aux0, self.extra_bytes, self.cls, self.name = mask, mask_xy, aux0, extra_bytes, cls, name
        self.frame_ms = frame_ms  # PARTICLES: the layer's frame_ms (rate)


class TextFx:
    """The text a filter recipe draws (v1: a filter draws its source text in its place). The main layer is the
    GLYPH text layer of the element (shared atlas, baked layout); a recipe changes it with blend, cmap (RGB colour
    map, map column = x - box x0 + K1), flags (COLOFF / ROWOFF with `wave`), params, curves, gain; or replaces it
    (`replace`: layers drawn instead). `below` / `above`: extra layers. Coordinates are the instance's: the text strip
    (v1's 1-bit strip of the laid-out text) has its pixel (0, 0) at (sx, sy), size w x h. cov(): that strip as a
    list of 0/255 (for recipes that need the lit pixels: halo, glitter)."""

    def __init__(self, color, sx, sy, w, h, cov_fn):
        self.color, self.sx, self.sy, self.w, self.h = color, sx, sy, w, h
        self._cov_fn, self._cov = cov_fn, None
        self.blend, self.cmap, self.flags, self.wave = P.B_OVER, None, 0, None
        self.params, self.curves, self.gain = {}, {}, None
        self.below, self.above, self.replace = [], [], None

    def cov(self):
        if self._cov is None:
            self._cov = self._cov_fn()
        return self._cov


class Ctx:
    """box: the instance box (panel coordinates, v1 element box); seed: the v1 instance seed; length: the slide's
    length in ms (None: a slide without an end); inputs: {k: (kind, w, h, bytes)} of the instance's assets."""

    def __init__(self, effect, box, seed, length, catalog=None, inputs=None):
        self.effect, self.box, self.seed, self.length = effect, box, seed & M32, length
        self.catalog, self.inputs = catalog or {}, inputs or {}

    @property
    def w(self):
        return self.box[2] - self.box[0]

    @property
    def h(self):
        return self.box[3] - self.box[1]


def sheet(frames):
    """frames: list of row strings of '0'..'9' (coverage 0..255 in tenths) of the same size -> COV8 sheet asset"""
    fh, fw = len(frames[0]), len(frames[0][0])
    cov = []
    for fr in frames:
        for row in fr:
            cov += [min(255, int(c) * 255 // 9) for c in row]
    return P.sheet_asset(fw, fh, [cov[i * fw * fh:(i + 1) * fw * fh] for i in range(len(frames))]), fw, fh
