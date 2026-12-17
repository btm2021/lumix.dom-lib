"""particles.py: the <particles> element and its presets (ADR-0157 sections 7, 8; V2_SPEC §5.4) -> one PARTICLES layer.

The card has no random generator and no notion of a preset: everything is decided here, integers only (no float, no
random, no hash()), so the same element + seed gives the same file byte for byte under CPython and Pyodide. Particle i,
field k draws h = deff_hash(seed, 16 * i + k) (recipes/_util.py, v1's integer hash), k fixed:
  0 position, 1 angle, 2 speed, 3 life, 4 phase, 5 colour, 6 skin / size / frame, 7 alpha, 8 sway amplitude,
  9 sway period, 10 sway phase  (fireworks groups use i = 256 + g)
Sine / cosine are the runtime's own Q15 table (dp_sin.h, dp_sin_q15).

Motion (all closed form, one record per particle):
  edge stream (emit top / bottom / left / right, infinite life): the particle crosses the box along the emit axis in
    its period P (solved for speed and gravity, the axis speed then trimmed so the crossing is exact); with wrap the
    end of a period is the edge it wraps over, so the restart cannot be seen
  box, infinite life, moving (fireflies): P = 2^20 ms (the runtime's clamp) and speeds rounded so a period moves a
    whole number of boxes: with wrap the motion never jumps; static (stars): P = 2^20, twinkle and sway loop in it
  life-limited: period = life (or 'period'), phases spread evenly (continuous) or equal (burst)

lower(attrs, w, h, ...) -> Lowered (records, sheet, blend, flags, rate, n, area); presets() lists the names."""
import re
from math import gcd

import pdp as P
import skins as S
from recipes._util import deff_hash


class ParticleError(Exception):
    pass


QSIN = [
    0, 201, 402, 603, 804, 1005, 1206, 1407, 1608, 1809, 2009, 2210, 2410, 2611, 2811, 3012,
    3212, 3412, 3612, 3811, 4011, 4210, 4410, 4609, 4808, 5007, 5205, 5404, 5602, 5800, 5998, 6195,
    6393, 6590, 6786, 6983, 7179, 7375, 7571, 7767, 7962, 8157, 8351, 8545, 8739, 8933, 9126, 9319,
    9512, 9704, 9896, 10087, 10278, 10469, 10659, 10849, 11039, 11228, 11417, 11605, 11793, 11980, 12167, 12353,
    12539, 12725, 12910, 13094, 13279, 13462, 13645, 13828, 14010, 14191, 14372, 14553, 14732, 14912, 15090, 15269,
    15446, 15623, 15800, 15976, 16151, 16325, 16499, 16673, 16846, 17018, 17189, 17360, 17530, 17700, 17869, 18037,
    18204, 18371, 18537, 18703, 18868, 19032, 19195, 19357, 19519, 19680, 19841, 20000, 20159, 20317, 20475, 20631,
    20787, 20942, 21096, 21250, 21403, 21554, 21705, 21856, 22005, 22154, 22301, 22448, 22594, 22739, 22884, 23027,
    23170, 23311, 23452, 23592, 23731, 23870, 24007, 24143, 24279, 24413, 24547, 24680, 24811, 24942, 25072, 25201,
    25329, 25456, 25582, 25708, 25832, 25955, 26077, 26198, 26319, 26438, 26556, 26674, 26790, 26905, 27019, 27133,
    27245, 27356, 27466, 27575, 27683, 27790, 27896, 28001, 28105, 28208, 28310, 28411, 28510, 28609, 28706, 28803,
    28898, 28992, 29085, 29177, 29268, 29358, 29447, 29534, 29621, 29706, 29791, 29874, 29956, 30037, 30117, 30195,
    30273, 30349, 30424, 30498, 30571, 30643, 30714, 30783, 30852, 30919, 30985, 31050, 31113, 31176, 31237, 31297,
    31356, 31414, 31470, 31526, 31580, 31633, 31685, 31736, 31785, 31833, 31880, 31926, 31971, 32014, 32057, 32098,
    32137, 32176, 32213, 32250, 32285, 32318, 32351, 32382, 32412, 32441, 32469, 32495, 32521, 32545, 32567, 32589,
    32609, 32628, 32646, 32663, 32678, 32692, 32705, 32717, 32728, 32737, 32745, 32752, 32757, 32761, 32765, 32766,
    32767,
]


def sin_q15(a):
    """dp_rows.c dp_sin_q15: a = angle, 65536 a turn"""
    a &= 0xFFFF
    q, r = a >> 14, a & 0x3FFF
    if q & 1:
        r = 0x4000 - r
    i, f = r >> 6, r & 63
    v = QSIN[256] if i >= 256 else QSIN[i] + (((QSIN[i + 1] - QSIN[i]) * f) >> 6)
    return -v if q >= 2 else v


def fnv1a(s):
    h = 0x811C9DC5
    for b in s.encode("utf-8"):
        h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF
    return h


PANEL = 192 * 64  # densities of the presets are for a 192x64 panel
T20 = 1 << 20     # runtime clock clamp of a particle (dp_particles_eval)
FADES = {"none": 0, "in-out": 1, "out": 2, "twinkle": 3}

# preset = parameters (units: px/s, %, px/s^2, px, ms; life 0 = infinite). skins: [(name, size or None, weight)];
# frame: "random" | "age" | ("loop", ms). The table of ADR-0157 section 8 (+ lixi).
PRESETS = {
    "snow": dict(count=60, emit="top", angle=90, speed=14, speed_var=30, sway=2, skins=[("dot", None, 7), ("flake", 2, 1)],
                 colors=[0xEBF0FF, 0xC8DCFF], alpha=220, alpha_var=15, wrap=True, rate=50),
    "snow-heavy": dict(count=140, emit="top", angle=90, speed=26, speed_var=40, wind=6, sway=3,
                       skins=[("dot", None, 2), ("flake", 2, 1), ("flake", 3, 1)], colors=[0xEBF0FF, 0xC8DCFF],
                       alpha=230, alpha_var=10, wrap=True),
    "rain": dict(count=50, emit="top", angle=100, speed=110, speed_var=20, skins=[("drop", 3, 1)], colors=[0x9CC4FF],
                 alpha=190, alpha_var=20, wrap=True),
    "rain-heavy": dict(count=120, emit="top", angle=105, speed=160, speed_var=25, skins=[("drop", 4, 1)],
                       colors=[0xB8D4FF], alpha=200, alpha_var=20, wrap=True),
    "confetti": dict(count=70, emit="top", angle=90, speed=30, speed_var=50, sway=4, skins=[("rect", 2, 1)],
                     frame=("loop", 180), colors=[0xFF3C3C, 0xFFDC28, 0x3CDC78, 0x508CFF, 0xFF64DC, 0xFF9632], wrap=True),
    "hearts": dict(count=16, emit="bottom", angle=-90, speed=12, speed_var=30, sway=3, life=5000, life_var=20,
                   fade="in-out", skins=[("heart", 5, 2), ("heart", 7, 1)], colors=[0xFF4D6D, 0xFF8FA3], wrap=True),
    "petals": dict(count=28, emit="top", angle=110, speed=16, speed_var=35, wind=5, sway=5, skins=[("petal", 3, 1)],
                   frame=("loop", 220), colors=[0xFFB7C5, 0xFF8FB1], wrap=True),
    "mai": dict(count=24, emit="top", angle=105, speed=15, speed_var=35, wind=4, sway=5, skins=[("blossom", 5, 1)],
                colors=[0xFFD23F, 0xFFB703], wrap=True),
    "leaves": dict(count=20, emit="top", angle=115, speed=20, speed_var=40, wind=8, sway=6, skins=[("leaf", 4, 1)],
                   frame=("loop", 260), colors=[0xE07A1F, 0xC44D00, 0x8A5A00], wrap=True),
    "fireworks": dict(count=120, groups=3, emit="cluster", angle=0, spread=360, speed=55, speed_var=45, gravity=40,
                      life=1400, period=2200, burst=True, fade="out", skins=[("dot", None, 3), ("plus", None, 1)],
                      colors=[0xFF3C3C, 0xFFDC3C, 0x3CC8FF, 0xFF64DC, 0x7CFF6A], blend="add", wrap=False, rate=25),
    "sparkles": dict(count=24, emit="box", speed=0, life=900, period=1600, fade="in-out", skins=[("spark", 3, 2), ("spark", 5, 1)],
                     colors=[0xFFFFFF, 0xFFF3B0], blend="add"),
    "stars": dict(count=40, emit="box", speed=0, fade="twinkle", skins=[("dot", None, 3), ("plus", None, 1)],
                  colors=[0xFFFFFF, 0xBFD7FF], blend="add"),
    "lanterns": dict(count=8, emit="bottom", angle=-90, speed=7, speed_var=30, wind=2, sway=3, life=12000, life_var=15,
                     fade="in-out", skins=[("lantern", 7, 1)], frame=("loop", 400), wrap=False),
    "bubbles": dict(count=18, emit="bottom", angle=-90, speed=18, speed_var=40, gravity=-4, sway=2, life=6000, life_var=20,
                    fade="out", skins=[("ring", 3, 2), ("ring", 5, 1)], colors=[0xBFE9FF], blend="add", wrap=True),
    "embers": dict(count=36, emit="bottom", angle=-90, spread=30, speed=22, speed_var=50, gravity=-10, wind=3, sway=2,
                   life=2400, life_var=30, fade="out", skins=[("dot", None, 2), ("plus", None, 1)], colors=[0xFFB347, 0xFF6A00, 0xFFE08A],
                   blend="add", wrap=False, rate=25),
    "fireflies": dict(count=12, emit="box", spread=360, speed=4, speed_var=60, sway=6, fade="twinkle",
                      skins=[("dot", None, 1), ("plus", None, 2)], colors=[0xD8FF6A], blend="add", wrap=True),
    "coins": dict(count=14, emit="top", angle=90, speed=34, speed_var=25, gravity=30, skins=[("coin", 5, 1)],
                  frame=("loop", 120), wrap=True, rate=25),
    "meteors": dict(count=12, emit="top right", angle=150, speed=120, speed_var=30, life=1100, period=3000, fade="out",
                    skins=[("streak", 8, 1)], colors=[0xFFFFFF, 0xCDE4FF], blend="add", wrap=False, rate=20),
    "lixi": dict(count=12, emit="top", angle=90, speed=22, speed_var=30, sway=4, skins=[("envelope", 7, 1)],
                 frame=("loop", 300), wrap=True),
}
DEFAULTS = dict(count=None, emit="top", angle=None, spread=None, speed=20, speed_var=0, gravity=0, wind=0, sway=0,
                sway_period=2000, life=0, life_var=0, period=None, burst=False, fade="none", skins=[("dot", None, 1)],
                frame="random", colors=[0xFFFFFF], alpha=255, alpha_var=0, blend="over", wrap=None, rate=33, seed=None,
                groups=1)
ATTRS = ("preset", "count", "emit", "angle", "spread", "speed", "speed-var", "gravity", "wind", "sway", "sway-period",
         "life", "life-var", "period", "burst", "fade", "skin", "frames", "frame", "size", "colors", "alpha",
         "alpha-var", "blend", "wrap", "rate", "seed")


def presets():
    return sorted(PRESETS)


# ------------------------------------------------------------------ attribute values
def _num(v, what, lo=None, hi=None, scale=1):
    """'12', '-4', '1.5' -> int(value * scale) (decimal, no float)"""
    import re
    m = re.fullmatch(r"\s*(-?)(\d+)(?:[.,](\d+))?\s*", v)
    if not m:
        raise ParticleError("%s='%s': a number" % (what, v))
    frac = m.group(3) or ""
    n = (int(m.group(2)) * 10 ** len(frac) + int(frac or 0)) * scale // 10 ** len(frac)
    n = -n if m.group(1) else n
    if (lo is not None and n < lo) or (hi is not None and n > hi):
        raise ParticleError("%s='%s': %s..%s" % (what, v, lo, hi))
    return n


def _ms(v, what):
    """'1800ms', '1.8s', '1800' -> ms; 'infinite' / 'none' -> 0"""
    s = v.strip().lower()
    if s in ("infinite", "none", "∞"):
        return 0
    if s.endswith("ms"):
        return _num(s[:-2], what, 0, 3600000)
    if s.endswith("s"):
        return _num(s[:-1], what, 0, 3600000, 1000)
    return _num(s, what, 0, 3600000)


def _color(v, what):
    import re
    s = v.strip().lower()
    if re.fullmatch(r"#[0-9a-f]{3}", s):
        return int("".join(c * 2 for c in s[1:]), 16)
    if re.fullmatch(r"#[0-9a-f]{6}", s):
        return int(s[1:], 16)
    raise ParticleError("%s: colour '%s' (#rgb or #rrggbb)" % (what, v))


def params(attrs):
    """merge defaults <- preset <- attributes -> dict (internal units). attrs: {name: value str} ('burst': any)."""
    bad = sorted(set(attrs) - set(ATTRS))
    if bad:
        raise ParticleError("unknown attribute '%s' (%s)" % (bad[0], ", ".join(ATTRS)))
    q = dict(DEFAULTS)
    pre = attrs.get("preset")
    if pre is not None:
        if pre not in PRESETS:
            raise ParticleError("preset '%s': %s" % (pre, ", ".join(presets())))
        q.update(PRESETS[pre])
    a = attrs
    for k, lo, hi in (("count", 1, P.PART_MAX_LAYER), ("angle", -3600, 3600), ("spread", 0, 360), ("speed", 0, 2000),
                      ("speed-var", 0, 100), ("gravity", -2000, 2000), ("wind", -2000, 2000), ("sway", 0, 127),
                      ("life-var", 0, 100), ("alpha-var", 0, 100), ("seed", 0, 0xFFFFFFFF)):
        if k in a:
            q[k.replace("-", "_")] = _num(a[k], k, lo, hi)
    if "alpha" in a:  # 0..1 or 0..255
        s = a["alpha"].strip()
        q["alpha"] = _num(s, "alpha", 0, 255, 255) if "." in s or s in ("0", "1") else _num(s, "alpha", 0, 255)
    for k in ("life", "period", "sway-period", "rate"):
        if k in a:
            q[k.replace("-", "_")] = _ms(a[k], k)
    if "burst" in a:
        q["burst"] = a["burst"].strip().lower() not in ("false", "0", "off", "no")
    if "fade" in a:
        if a["fade"] not in FADES:
            raise ParticleError("fade='%s': %s" % (a["fade"], ", ".join(FADES)))
        q["fade"] = a["fade"]
    if "blend" in a:
        if a["blend"] not in ("over", "add"):
            raise ParticleError("blend='%s': over or add" % a["blend"])
        q["blend"] = a["blend"]
    if "wrap" in a:
        q["wrap"] = a["wrap"].strip().lower() not in ("false", "0", "off", "no", "none")
    if "emit" in a:
        q["emit"] = a["emit"]
    if "colors" in a:
        q["colors"] = [_color(c, "colors") for c in a["colors"].replace(",", " ").split()] or q["colors"]
    if "frame" in a:
        f = a["frame"].split()
        if f in (["random"], ["age"]):
            q["frame"] = f[0]
        elif len(f) == 2 and f[0] == "loop":
            q["frame"] = ("loop", _ms(f[1], "frame loop"))
        else:
            raise ParticleError("frame='%s': random, age or 'loop 120ms'" % a["frame"])
    if "skin" in a or "size" in a:
        names = a["skin"].split() if "skin" in a else list(dict.fromkeys(n for n, _, _ in q["skins"]))
        sizes = [_num(s, "size", 1, P.PART_FRAME_MAX) for s in a["size"].split()] if "size" in a else [None]
        sk = []
        for n in names:
            if n.startswith("url("):
                sk.append((n, None, 1))
                continue
            if n not in S.NAMES:
                raise ParticleError("skin '%s': %s or url(#image id)" % (n, ", ".join(S.NAMES)))
            for z in ([None] if n in S.SHAPES else sizes):
                if z is not None and z not in S.sizes(n):
                    raise ParticleError("skin %s has no size %d (%s)" % (n, z, " ".join(map(str, S.sizes(n)))))
                sk.append((n, z, 1))
        q["skins"] = sk
    if "frames" in a:
        q["frames"] = _num(a["frames"], "frames", 1, P.PART_FRAMES_MAX)
    if q["frame"] != "random" and q["frame"] != "age" and q["frame"][1] < 16:
        raise ParticleError("frame loop %d ms: at least 16" % q["frame"][1])
    return q


# ------------------------------------------------------------------ skins -> one sheet
def _sheet(q, image):
    """-> (entries [(shape, nframes, weight)], sheet asset or None, frame area): every sheet skin padded to one frame
    box, centred; image(id) -> (w, h, r, g, b) of an <img> for url(#id) skins"""
    import re
    ents, frames, kind, fw, fh = [], [], None, 1, 1
    built = []
    for name, size, wt in q["skins"]:
        if name in S.SHAPES:
            ents.append((S.SHAPES[name], 1, wt))
            continue
        m = re.fullmatch(r"url\(\s*#([\w.-]+)\s*\)", name)
        if m:
            got = image(m.group(1)) if image else None
            if not got:
                raise ParticleError("skin %s: no <img id=\"%s\"> in the scene" % (name, m.group(1)))
            iw, ih, r, g, b = got
            nf = q.get("frames", 1)
            if ih % nf:
                raise ParticleError("skin %s: %d px high, not %d frames" % (name, ih, nf))
            gray = all(r[i] == g[i] == b[i] for i in range(iw * ih))
            k = "cov8" if gray else "rgba"
            px = r if gray else [(0, 0, 0, 0) if (r[i], g[i], b[i]) == (255, 0, 255) else (r[i], g[i], b[i], 255)
                                 for i in range(iw * ih)]  # magenta = transparent, as a canvas sprite sheet
            fhh = ih // nf
            fr = [px[j * iw * fhh:(j + 1) * iw * fhh] for j in range(nf)]
            w_, h_ = iw, fhh
        else:
            k, w_, h_, fr = S.frames(name, size)
        if kind is not None and k != kind:
            raise ParticleError("skins mix colour (RGBA) and tinted (coverage) frames: one kind per element")
        kind = k
        if w_ > P.PART_FRAME_MAX or h_ > P.PART_FRAME_MAX:
            raise ParticleError("skin %s: frame %dx%d, at most %dx%d" % (name, w_, h_, P.PART_FRAME_MAX, P.PART_FRAME_MAX))
        fw, fh = max(fw, w_), max(fh, h_)
        built.append((w_, h_, fr, wt))
    for w_, h_, fr, wt in built:
        ox, oy = (fw - w_) // 2, (fh - h_) // 2
        ents.append((2 + len(frames), len(fr), wt))
        for f in fr:
            z = 0 if kind == "cov8" else (0, 0, 0, 0)
            pad = [z] * (fw * fh)
            for y in range(h_):
                for x in range(w_):
                    pad[(y + oy) * fw + x + ox] = f[y * w_ + x]
            frames.append(pad)
    if len(frames) > P.PART_FRAMES_MAX:
        raise ParticleError("%d skin frames, at most %d" % (len(frames), P.PART_FRAMES_MAX))
    if not frames:
        return ents, None, 0, (0, 0)
    sheet = P.sheet_asset(fw, fh, frames) if kind == "cov8" else P.rgba_sheet_asset(fw, fh, frames)
    return ents, sheet, fw * fh, (fw, fh)


# ------------------------------------------------------------------ motion
def _travel_ms(v, a, D):
    """smallest P (ms, 1..2^20) with v P + ((a P) >> 9) P >= D << 16 (Q16 px, v Q16 px/ms, a Q24 px/ms^2, both along
    the travel), the runtime's position formula; None if it never gets there"""
    T = D << 16

    def f(t):
        return v * t + ((a * t) >> 9) * t
    hi = T20
    if a < 0:  # decelerating: f rises until v + a t / 256 = 0
        hi = min(hi, max(1, (v * 256) // -a))
    if f(hi) < T:
        return None
    lo = 1
    while lo < hi:
        m = (lo + hi) // 2
        if f(m) >= T:
            hi = m
        else:
            lo = m + 1
    return lo


def _quant(v, n):
    """v (Q16 px/ms) rounded so that v * 2^20 is a whole number of n-px boxes"""
    unit = (16 // gcd(n, 16)) * n // 16
    return ((2 * v + unit) // (2 * unit)) * unit


def _var(base, pct, h):
    """base * (1 +- pct %), h's low 16 bits uniform"""
    return base * (6553600 + pct * (2 * (h & 0xFFFF) - 65536)) // 6553600


class Lowered:
    def __init__(self, **kw):
        self.__dict__.update(kw)


def lower(attrs, w, h, seed_default=0, image=None):
    """one <particles> element (attrs: its particle attributes as strings) in a w x h box -> Lowered: parts (pdp
    ptab_asset dicts), sheet (asset or None), blend, flags, rate, n, area, q (the merged parameters)"""
    q = params(attrs)
    seed = q["seed"] if q["seed"] is not None else seed_default
    ents, sheet, farea, (sw, sh) = _sheet(q, image)
    area1 = {0: 1, 1: 5}
    # count: as written, else the preset's scaled to the box (192x64 densities), within the caps
    n = q["count"] if "count" in attrs else max(1, min(P.PART_MAX_LAYER, (q["count"] or 40) * w * h // PANEL))
    tw = sum(e[2] for e in ents)
    worst = max(area1.get(e[0], farea) for e in ents)
    if "count" not in attrs:
        n = max(1, min(n, P.PART_MAX_AREA // worst))
    emit = q["emit"].split()
    kind = emit[0]
    edges = [e for e in emit if e in ("top", "bottom", "left", "right")]
    if kind in ("point", "line"):
        try:
            pts = [int(x) for x in emit[1:]]
        except ValueError:
            raise ParticleError("emit='%s': numbers" % q["emit"])
        if len(pts) != (2 if kind == "point" else 4):
            raise ParticleError("emit='%s': point X Y or line X0 Y0 X1 Y1 (px in the box)" % q["emit"])
    elif kind not in ("box", "cluster") and (not edges or len(edges) != len(emit)):
        raise ParticleError("emit='%s': top, bottom, left, right (several: any of them), box, point X Y, line X0 Y0 X1 Y1"
                            % q["emit"])
    angle = q["angle"] if q["angle"] is not None else (
        {"top": 90, "bottom": -90, "left": 0, "right": 180}.get(edges[0] if edges else "", 0))
    spread = q["spread"] if q["spread"] is not None else (0 if edges else 360)
    life, burst, groups = q["life"], q["burst"], max(1, q["groups"])
    stream = bool(edges) and not life
    wrap = q["wrap"] if q["wrap"] is not None else (stream or (kind == "box" and not life and q["speed"] > 0))
    if q["gravity"] and not life and not stream:
        raise ParticleError("gravity with an infinite life needs an edge emitter (top, bottom, left, right) or a life")
    m = (max(sw, sh) + 1) // 2 + 1 if sheet else 2  # outside margin of non-wrap edge emitters
    fade = FADES[q["fade"]]
    blend = P.B_ADD if q["blend"] == "add" else P.B_OVER
    ay = q["gravity"] * (1 << 24) // 1000000
    wind = q["wind"] * 65536 // 1000
    fr = q["frame"]
    per_g = max(1, n // groups)
    gpts = []
    for g in range(groups):
        hg = deff_hash(seed, 16 * (P.PART_MAX_LAYER + g))
        gpts.append(((w * 15 // 100 + hg % (w * 70 // 100 + 1)) << 16,
                     (h * 15 // 100 + (hg >> 16) % (h * 40 // 100 + 1)) << 16, deff_hash(hg, 5)))
    parts, area = [], 0

    def H(i, k):
        return deff_hash(seed, 16 * i + k)
    for i in range(n):
        g = min(groups - 1, i // per_g)
        hp = H(i, 0)
        u, v = hp & 0xFFFF, hp >> 16
        # skin
        hs = H(i, 6)
        x = hs % tw
        for shape, nf, wt in ents:
            if x < wt:
                break
            x -= wt
        rec = dict(shape=shape, nframes=1, fmode=0, frame_ms=0)
        if shape >= 2 and nf > 1:
            if fr == "random":
                rec["shape"] = shape + (hs >> 16) % nf
            else:
                rec.update(nframes=nf, fmode=1 if fr == "age" else 2, frame_ms=0 if fr == "age" else fr[1])
        area += area1.get(shape, farea)
        # velocity
        th = angle * 65536 // 360 + (((H(i, 1) & 0xFFFF) * (spread * 65536 // 360)) >> 16) - spread * 65536 // 720
        sp = _var(q["speed"] * 65536, q["speed_var"], H(i, 2)) // 1000  # Q16 px/ms
        vx = (sp * sin_q15(th + 16384)) >> 15
        vy = (sp * sin_q15(th)) >> 15
        vx += wind
        lf = _var(life, q["life_var"], H(i, 3)) if life else 0
        # position (Q16, box-relative)
        if kind == "cluster":
            x0, y0 = gpts[g][0], gpts[g][1]
        elif kind == "point":
            x0, y0 = pts[0] << 16, pts[1] << 16
        elif kind == "line":
            x0 = (pts[0] << 16) + u * (pts[2] - pts[0])
            y0 = (pts[1] << 16) + u * (pts[3] - pts[1])
        elif kind == "box":
            x0, y0 = u * w, v * h
        else:
            lens = [w if e in ("top", "bottom") else h for e in edges]
            k = (v * sum(lens)) >> 16
            e = edges[-1]
            for ee, ln in zip(edges, lens):
                if k < ln:
                    e = ee
                    break
                k -= ln
            off = 0 if wrap else m
            x0, y0 = {"top": (u * w, -off << 16), "bottom": (u * w, (0 if wrap else h - 1 + m) << 16),
                      "left": (-off << 16, u * h), "right": ((0 if wrap else w - 1 + m) << 16, u * h)}[e]
        ax = 0
        # period, phase
        if stream:
            e = edges[0]
            down = e in ("top", "left")
            ver = e in ("top", "bottom")
            va, aa = (vy, ay) if ver else (vx, ax)
            sg = 1 if down else -1
            D = (h if ver else w) + (0 if wrap else 2 * m)
            Pm = _travel_ms(sg * va, sg * aa, D)
            if Pm is None:
                raise ParticleError("emit %s: angle / speed / gravity never cross the box" % e)
            va = sg * (((D << 16) - ((sg * aa * Pm) >> 9) * Pm) // Pm)
            vx, vy = (vx, va) if ver else (va, vy)
            period = Pm
            phase = H(i, 4) % period
        elif life:
            period = q["period"] if q["period"] is not None else lf
            period = max(period, lf) if period else 0
            off = g * period // groups if (groups > 1 and period) else 0
            phase = off if burst else (i * period // n + off) % period if period else 0
        else:  # infinite life in the box
            period = T20
            phase = H(i, 4) % period
            if sp and wrap:
                vx, vy = _quant(vx, w), _quant(vy, h)
        # colour, alpha
        # one colour per group (fireworks: each burst its own, neighbours differ)
        col = q["colors"][(H(i, 5) if groups == 1 else gpts[0][2] + g) % len(q["colors"])]
        al = max(0, min(255, _var(q["alpha"], q["alpha_var"], H(i, 7))))
        # sway
        sw_amp = sw_inc = sw_ph = 0
        if q["sway"]:
            sw_amp = max(-P.PART_SWAY_MAX, min(P.PART_SWAY_MAX, _var(q["sway"] * 256, 30, H(i, 8))))
            per = max(16, _var(q["sway_period"], 30, H(i, 9)))
            sw_inc = max(1, (65536 + per // 2) // per)
            sw_ph = H(i, 10) & 0xFFFF
        if rec["fmode"] == 1 and not (lf or period):
            raise ParticleError("frame='age' needs a life or a period")
        rec.update(x0=x0, y0=y0, vx=vx, vy=vy, ax=ax, ay=ay, phase=phase, period=period, life=lf,
                   color=(al << 24) | col, env=fade, sway_amp=sw_amp, sway_inc=sw_inc, sway_ph=sw_ph)
        parts.append(rec)
    if area > P.PART_MAX_AREA:
        raise ParticleError("%d particles of %d px skin frames: %d px, at most %d a slide (fewer, or smaller skins)"
                        % (n, farea, area, P.PART_MAX_AREA))
    return Lowered(parts=parts, sheet=sheet, blend=blend, flags=P.LF_WRAP if wrap else 0, rate=max(1, min(1000, q["rate"])),
                   n=n, area=area, q=q)


ELEMENT_ATTRS = ("id", "class", "style", "rect", "z", "hidden", "edit", "short", "desc")  # an element's (prepare.py)
TAG = re.compile(r"<particles\b((?:[^>\"']|\"[^\"]*\"|'[^']*')*?)(/?)>(\s*</particles\s*>)?")
ATTR = re.compile(r"([A-Za-z_][\w:.-]*)(?:\s*=\s*(\"[^\"]*\"|'[^']*'|[^\s\"'>/]+))?")


def rewrite(src):
    """the scene text with each <particles .../> as an empty <div> (its id, style, rect, class, ...: the front end
    places it like any element; the lines stay) -> (text, {id: (particle attributes, line)}). No id: _p1, _p2, ..."""
    found = {}

    def sub(mo):
        line = mo.string.count("\n", 0, mo.start()) + 1 + base[0]
        if not mo.group(2) and not mo.group(3):
            raise ParticleError("line %d: <particles> is empty: <particles .../>" % line)
        keep, pa = [], {}
        for a in ATTR.finditer(mo.group(1)):
            k, v = a.group(1), a.group(2)
            v = None if v is None else v[1:-1] if v[:1] in "\"'" else v
            if k in ATTRS:
                pa[k] = "" if v is None else v
            elif k in ELEMENT_ATTRS:
                keep.append((k, v))
            else:
                raise ParticleError("line %d: <particles>: unknown attribute '%s' (%s; %s)"
                                    % (line, k, ", ".join(ELEMENT_ATTRS), ", ".join(ATTRS)))
        pid = next((v for k, v in keep if k == "id"), None)
        if not pid:
            pid = "_p%d" % (len(found) + 1)
            keep.insert(0, ("id", pid))
        if pid in found:
            raise ParticleError("line %d: id '%s' used twice" % (line, pid))
        found[pid] = (pa, line)
        # a leaf for the front end (an empty div is a group): a rect whose own drawing the compiler replaces
        keep = [(k, v) for k, v in keep if k != "style"] + [("style", "background:#000000; " + dict(keep).get("style", ""))]
        body = " ".join(k if v is None else '%s="%s"' % (k, v) for k, v in keep)
        return "<div %s></div>%s" % (body, "\n" * mo.group(0).count("\n"))
    out, base = [], [0]
    for p in re.split(r"(<!--.*?-->)", src, flags=re.S):  # not inside comments
        out.append(p if p.startswith("<!--") else TAG.sub(sub, p))
        base[0] += p.count("\n")
    return "".join(out), found


def build_layer(sl, attrs, box, seed=0, image=None, params=None):
    """tests and tools: the layer of one element on a pdp slide (box = panel rect); -> (layer, Lowered)"""
    lw = lower(attrs, box[2] - box[0], box[3] - box[1], seed, image)
    L = sl.layer(P.KIND_PARTICLES, box=box, blend=lw.blend, flags=lw.flags, frame_ms=lw.rate, params=params,
                 refs=[P.ptab_asset(lw.parts)] + ([lw.sheet] if lw.sheet else []))
    return L, lw
