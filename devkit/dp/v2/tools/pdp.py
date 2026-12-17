#!/usr/bin/env python3
"""pdp.py: writer, reader, checker and dumper for the display program format (.pdp), V2_SPEC.md (format 4, "runtime v4"),
and the writer / checker of decks (.pdk: a list of .pdp scenes with transitions).

Library (stdlib only):
    p = Pdp(192, 64)
    s = p.slide(dur_ms=5000, overlap_ms=500)
    L = s.layer(KIND_SPRITE, box=(0, 0, 192, 64), refs=[rgb_asset(w, h, r, g, b)], blend=B_COPY)
    L.anim(P_X, 0, 1000, -192, 0, ease=0)
    f = Font(h, [(cp, w, adv, coverage), ...])               # glyph source (1-bit atlas when coverage is 0/255)
    s.text_layer(f, 'SALE 50', box=(0, 40, 192, 50), align='center', color=0xFFD000)
    data = p.build()                      # bytes; memory plan, reciprocals, wake lists, draw lists computed here

The builder computes everything the runtime would otherwise compute per frame: segment reciprocals, t_static,
per-layer wake intervals and frame hints, per-slide occlusion runs (draw lists), native band planes, particle
envelope reciprocals, glyph layouts and the shared glyph atlases.

CR-12 (ADR-0141): p.externalize(min_payload) turns images read only as ref[0] of SPRITE / AFFINE / TILEMAP into
ExtImage (own LMA1 file, p.ext_files after build: name -> bytes); p.live_source(EXT_VIDEO | EXT_STREAM, buffer, ...)
adds a live source entry. A file without either is byte for byte what it was.

Format 3 adds (all optional for callers, source compatible): Pdp(..., lead_ms=0) prefetch lead; hot/cold RAM split
(buffers and native scratch are cold); occlusion runs with an x-range; SPRITE/COVMAP K3/K4 source offset (sx, sy).

Command line:
    pdp.py check FILE                  structural validation of a .pdp, .pdk or .lma (the card does none)
    pdp.py dump FILE                   human readable listing
    pdp.py plan FILE.pdp [--rate B/S] [--margin MS] [--budget BYTES] [--fill] [--z DIR] [--lmz N] [--inflate-rate B/S]
                                       CR-14: the residency plan of the external images (plan_compute); --z: the
                                       pictures as stored in DIR (LMZ1-wrapped ones are read wrapped, then inflated,
                                       only with --lmz 2: the target's "lmz"; default 1 = planned as raw)
A FILE in an LMZ1 container (ADR-0145 section 2, v2/compiler/lmz.py) is unwrapped first by every command.
    pdp.py deck OUT.pdk [--loop] [--lead MS] [--intro KIND:MS] SCENE.pdp:DUR_MS[:KIND:MS] ...
                                       a deck: scenes played in order, each DUR_MS long, entering with transition KIND
                                       (cut, fade, left, right, up, down, wipe) over MS; RAM = heaviest adjacent pair
"""
import hashlib
import struct
import sys
import zlib

MAGIC = 0x5044504C
VERSION = 5
CTX_BYTES = 1024
HDR = 144
NAME_TEXT, NAME_VALUE = 0, 1
REF_GLOBAL = 0x80000000
NPARAM = 12
LST_BYTES = 64
SEG_BYTES = 24
SEG_MAX_DUR = 1 << 24

KIND_SPRITE, KIND_INDEXED, KIND_NOISE, KIND_PARTICLES, KIND_COVMAP, KIND_BUFFER, KIND_AFFINE, KIND_GLYPH, KIND_NATIVE = range(1, 10)
# header flags (ADR-0155): bits 0..1 = row-op hint for the card (auto: the card's own pick per op; swar / pie: that
# table for this scene, after the card's self-check), other bits 0
HF_ROWOPS = 3
HINT_AUTO, HINT_SWAR, HINT_PIE = 0, 1, 2
ROWOPS_HINTS = {'auto': HINT_AUTO, 'swar': HINT_SWAR, 'pie': HINT_PIE}

# scene transition flags (header scene_tr): 0 = on, at the end, 500 ms; scene_tr_pack / scene_tr_read
STR_SET, STR_START, STR_OFF, STR_MS, STR_MAX_MS = 0x8000, 0x1000, 0x2000, 0x0FFF, 2000


def scene_tr_pack(on=True, anchor='end', ms=500):
    """the header value: 0 for the default, else explicit (ms 0..2000; off: ms and anchor not stored)"""
    assert anchor in ('end', 'start') and 0 <= ms <= STR_MAX_MS
    if not on:
        return STR_SET | STR_OFF
    if anchor == 'end' and ms == 500:
        return 0
    return STR_SET | (STR_START if anchor == 'start' else 0) | ms


def scene_tr_read(H):
    """(on, anchor, ms) from a parsed header"""
    v = H['scene_tr']
    if not v & STR_SET:
        return True, 'end', 500
    return not v & STR_OFF, 'start' if v & STR_START else 'end', v & STR_MS


# CR-14 residency plan (section "residency plan" below)
PLAN_MAGIC = 0x4E4C5058  # "XPLN"
PLAN_VERSION = 1
PLAN_PIN = 1
PLAN_HDR_FMT = '<IHHII'  # magic, n_rows, version, peak_bytes, rate_bps
PLAN_ROW_FMT = '<IIIHH'  # load_ms, need_ms, free_ms, ext, flags
PLAN_RATE = 213_000      # bytes / s the card reads (one reader, one file at a time): lab card ~48 ms per 10 240 B (firmware commit eae7210e, compression-1.5.9.md)
PLAN_SLACK = ((2, 1), (3, 2), (5, 4))  # read times tried, longest first, to open the windows earlier (a slow read
#   of up to 2x still lands; bounded: a window held longer keeps less of the budget for the next ad's reads)
PLAN_MARGIN_MS = 100     # added to every read
PLAN_COPIES = 4          # periods unrolled to find the steady read schedule
PLAN_INFLATE_RATE = 1_200_000  # B/s of F out of the card's ROM tinfl (LMZ1): card M5 14/12 (ad-bds.pdp 142 384 B: avg 1.64 MB/s, worst rep 1.23 MB/s; firmware compression-1.5.9.md 6.2)
#                                ("1-2 MB/s"); lead replaces it with the card measure M5
LMZ_MAGIC = b'LMZ1'
KIND_TILEMAP = 10  # reserved extension point: implemented in dp_tile.c by agent S (check needs TILE_CHECK set)
KIND_NAMES = {1: 'SPRITE', 2: 'INDEXED', 3: 'NOISE', 4: 'PARTICLES', 5: 'COVMAP', 6: 'BUFFER', 7: 'AFFINE', 8: 'GLYPH', 9: 'NATIVE',
              10: 'TILEMAP'}
TILE_CHECK = None  # agent S: function (d, H, chunk_base, chunk_end, layer_tuple) -> None or raises CheckError
SPAN_ROWS = 8      # rows per x-span band of the dirty map
B_COPY, B_OVER, B_ADD = 0, 1, 2
LF_ROWOFF, LF_COLOFF, LF_WRAP, LF_IDX0T, LF_ALIGN_C, LF_ALIGN_R = 1, 2, 4, 8, 16, 32
P_X, P_Y, P_ALPHA, P_VIS = 0, 1, 2, 3
K0, K1, K2, K3, K4, K5, K6, K7 = range(4, 12)
P_SX, P_SY = K3, K4  # SPRITE / COVMAP source offset (format 4)
(A_RGB, A_RGBA, A_COV8, A_COV1, A_IDX8, A_PAL, A_WAVE, A_LUT, A_PTAB, A_STR, A_ATLAS, A_ATLAS1, A_GLAYOUT, A_RGB6,
 A_RGB6A8, A_RGB6P, A_RGB6PA8, A_RGB6PA1) = range(1, 19)
FMT_NAMES = {1: 'RGB', 2: 'RGBA', 3: 'COV8', 4: 'COV1', 5: 'IDX8', 6: 'PAL', 7: 'WAVE', 8: 'LUT', 9: 'PTAB', 10: 'STR',
             11: 'ATLAS', 12: 'ATLAS1', 13: 'GLAYOUT', 14: 'RGB6', 15: 'RGB6A8', 16: 'RGB6P', 17: 'RGB6PA8', 18: 'RGB6PA1'}
OPAQUE_FMTS = (A_RGB, A_RGB6, A_RGB6P)
IMG_FMTS = (A_RGB, A_RGBA, A_RGB6, A_RGB6A8, A_RGB6P, A_RGB6PA8, A_RGB6PA1)
SF_UNDER = 1
AF_SPANS, AF_EXT = 1, 2
# CR-12 / CR-13 (ADR-0141): external assets
EXT_IMAGE, EXT_VIDEO, EXT_STREAM = 1, 2, 3
FIT_COVER, FIT_CONTAIN, FIT_FILL = 0, 1, 2  # = LMX_RTC_FIT_*
EXT_LOOP = 4
MAX_EXT = 256
LMA_MAGIC = b'LMA1'
LMA_HDR = 16
EXT_FMT = '<BBBBI8sII'  # kind, flags, buffer, 0, size, id, crc, aux
EXT_USES = {1: IMG_FMTS, 7: (A_RGB, A_RGBA, A_RGB6, A_RGB6A8), 10: (A_RGB, A_RGBA)}  # kind -> ref[0] formats (C: EXT_OK)
DEFF2_F_OPAQUE, DEFF2_F_ADD = 1, 2
SRC_NONE, SRC_COVERAGE, SRC_RGBA = 0, 1, 2
EASE_LINEAR, EASE_STEP = 0, 1
T_NEVER = 0xFFFFFFFF
AUX_STR = 0xFFFF      # GLYPH: static UTF-8 string ref[2], laid out at run time
AUX_LAYOUT = 0xFFFE   # GLYPH: baked layout ref[2] (GLAYOUT), no run-time layout


def al16(x):
    return (x + 15) & ~15


def al4(x):
    return (x + 3) & ~3


def pad16(b):
    return b + bytes(al16(len(b)) - len(b))


def mul255(a, b):
    x = a * b + 128
    return (x + (x >> 8)) >> 8


# ------------------------------------------------------------------ exact integer formulas shared with the runtime
def seg_rcp(d):
    """segment reciprocal (V2_SPEC §3.4): returns (rcp 40 bit, shift)."""
    assert 1 <= d <= SEG_MAX_DUR
    L = d.bit_length()
    return -(-(1 << (38 + L)) // d), 22 + L


def seg_u(dt, d):
    rcp, sh = seg_rcp(d)
    return min(65535, (dt * rcp) >> sh)


def asr(v, s):
    return v >> s  # Python >> on ints is an arithmetic (floor) shift


def seg_value(seg, lt, eases):
    """reference evaluation of one segment (param, ease, t0, t1, v0, v1) at layer time lt >= t0 (big integers)."""
    param, ease, t0, t1, v0, v1 = seg
    if lt >= t1:
        return v1
    if ease == EASE_STEP:
        return v0
    u = seg_u(lt - t0, t1 - t0)
    if ease == EASE_LINEAR:
        e = u
    else:
        tab = eases[ease - 2]
        i, f = u >> 8, u & 255
        e = tab[i] + asr((tab[i + 1] - tab[i]) * f, 8)
    return v0 + asr((v1 - v0) * e, 16)


def env_rcp(L):
    """particle envelope reciprocal: ceil(2^47 / L) (48 bits), 0 when L == 0."""
    return -(-(1 << 47) // L) if L else 0


def expand6(v):
    return ((v << 2) | (v >> 4)) & 255


BAYER4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]


def to6(v8, x=0, y=0, dither=False):
    """8-bit -> 6-bit channel: round(v * 63 / 255); dither: 4x4 ordered threshold in place of the rounding."""
    if dither:
        t = BAYER4[(y & 3) * 4 + (x & 3)]  # 0..15
        return min(63, (v8 * 63 * 16 + t * 255) // (255 * 16))
    return (v8 * 63 + 127) // 255


# ------------------------------------------------------------------ assets
class Asset:
    """An encoded asset: 16-byte header + optional table after it + 16-aligned data + optional span table."""

    def __init__(self, fmt, w, h, stride, data, pre=b'', aux_val=None, spans=None, flags=0):
        self.fmt, self.w, self.h, self.stride, self.flags = fmt, w, h, stride, flags
        self.data, self.pre, self.aux_val, self.spans = bytes(data), bytes(pre), aux_val, spans

    def encode(self):
        data_off = al16(16 + len(self.pre))
        body = bytearray(data_off - 16)
        body[:len(self.pre)] = self.pre
        out = bytearray(16) + body + self.data
        aux = self.aux_val if self.aux_val is not None else 0
        flags = self.flags
        if self.spans is not None:
            flags |= AF_SPANS
            while len(out) % 4:
                out.append(0)
            aux = len(out)
            for x0, x1 in self.spans:
                out += struct.pack('<HH', x0, x1)
        struct.pack_into('<BBHHHII', out, 0, self.fmt, flags, self.w, self.h, self.stride, data_off, aux)
        return pad16(bytes(out))


def lma_file(payload, bits=8):
    """LMA1: 16-byte header {"LMA1", CRC-32 of [8, size), size, kind 1, bits, 0} + the payload (one asset's bytes)."""
    size = LMA_HDR + len(payload)
    assert len(payload) % 16 == 0 and len(payload) >= 16
    body = struct.pack('<IBBH', size, 1, bits, 0) + payload
    return LMA_MAGIC + struct.pack('<I', zlib.crc32(body) & 0xFFFFFFFF) + body


class ExtImage(Asset):
    """CR-12: an image baked into its own LMA1 file (name = 16 hex digits of the SHA-256 of the file). Used only as
    ref[0] of SPRITE / AFFINE / TILEMAP; the .pdp holds a 16-byte stub (DP_AF_EXT) in its global part. No span table."""

    def __init__(self, asset, bits=8):
        Asset.__init__(self, asset.fmt, asset.w, asset.h, asset.stride, asset.data, asset.pre, asset.aux_val)
        assert self.fmt in IMG_FMTS and not self.pre, 'external: images only'
        self.payload = Asset.encode(self)
        self.lma = lma_file(self.payload, bits)
        self.id = hashlib.sha256(self.lma).digest()[:8]
        self.name = self.id.hex()
        self.index = None  # ext entry, set by Pdp.build

    def encode(self):
        fmt, fl, w, h, stride, doff, aux = struct.unpack_from('<BBHHHII', self.payload)
        return struct.pack('<BBHHHII', fmt, AF_EXT, w, h, stride, doff, self.index)


def _plane(vals, w, h, stride):
    out = bytearray(h * stride)
    for y in range(h):
        out[y * stride:y * stride + w] = bytes(vals[y * w:(y + 1) * w])
    return out


def _spans(alpha, w, h):
    sp = []
    for y in range(h):
        row = alpha[y * w:(y + 1) * w]
        nz = [i for i, v in enumerate(row) if v]
        sp.append((nz[0], nz[-1] + 1) if nz else (0, 0))
    return sp


def _bits(a, w, h, s):
    out = bytearray(h * s)
    for y in range(h):
        for x in range(w):
            if a[y * w + x]:
                out[y * s + (x >> 3)] |= 0x80 >> (x & 7)
    return out


def rgb_asset(w, h, r, g, b):
    """Opaque planar sprite; r, g, b: w*h values each."""
    s = al16(w)
    return Asset(A_RGB, w, h, s, _plane(r, w, h, s) + _plane(g, w, h, s) + _plane(b, w, h, s))


def rgba_asset(w, h, r, g, b, a, spans=True):
    """Straight-alpha input, stored premultiplied (mul255)."""
    s = al16(w)
    pr = [mul255(r[i], a[i]) for i in range(w * h)]
    pg = [mul255(g[i], a[i]) for i in range(w * h)]
    pb = [mul255(b[i], a[i]) for i in range(w * h)]
    return Asset(A_RGBA, w, h, s, _plane(pr, w, h, s) + _plane(pg, w, h, s) + _plane(pb, w, h, s) + _plane(a, w, h, s),
                 spans=_spans(a, w, h) if spans else None)


def cov8_asset(w, h, a, spans=True):
    s = al16(w)
    return Asset(A_COV8, w, h, s, _plane(a, w, h, s), spans=_spans(a, w, h) if spans else None)


def cov1_asset(w, h, a, spans=True):
    s = al4((w + 7) // 8)
    return Asset(A_COV1, w, h, s, _bits(a, w, h, s), spans=_spans(a, w, h) if spans else None)


def _pack6_row(vals):
    out = bytearray()
    for i in range(0, len(vals), 4):
        q = list(vals[i:i + 4]) + [0] * (4 - len(vals[i:i + 4]))
        x = q[0] | q[1] << 6 | q[2] << 12 | q[3] << 18
        out += bytes((x & 255, (x >> 8) & 255, (x >> 16) & 255))
    return out


def rgb6_stride(fmt, w):
    """colour plane row bytes of a 6-bit format; alpha plane row bytes (0 = none)."""
    if fmt in (A_RGB6, A_RGB6A8):
        return al16(w), (al16(w) if fmt == A_RGB6A8 else 0)
    cs = al4(3 * ((w + 3) // 4))
    return cs, (al4(w) if fmt == A_RGB6PA8 else al4((w + 7) // 8) if fmt == A_RGB6PA1 else 0)


def rgb6_asset(w, h, r, g, b, a=None, packed=False, alpha_bits=8, dither=False):
    """Picture with 6-bit channels (expansion v8 = (v6 << 2) | (v6 >> 4)). 8-bit input, converted with rounding (or a 4x4
    ordered dither). a: straight alpha (None = opaque); stored premultiplied, colour clamped so expand(c6) <= a.
    packed: 18 bits per pixel (each plane: 4 samples in 3 bytes, rows aligned); else one byte per sample.
    alpha_bits 1 (packed only): 1-bit alpha plane (a >= 128 -> 255, else 0)."""
    n = w * h
    if a is None:
        fmt = A_RGB6P if packed else A_RGB6
    elif packed:
        fmt = A_RGB6PA1 if alpha_bits == 1 else A_RGB6PA8
    else:
        assert alpha_bits == 8, 'unpacked 6-bit pictures take an 8-bit alpha'
        fmt = A_RGB6A8
    if a is not None and alpha_bits == 1:
        a = [255 if v >= 128 else 0 for v in a]
    planes = []
    for ch in (r, g, b):
        q = []
        for i in range(n):
            x, y = i % w, i // w
            if a is None:
                q.append(to6(ch[i], x, y, dither))
            else:
                v = to6(mul255(ch[i], a[i]), x, y, dither)
                while v and expand6(v) > a[i]:
                    v -= 1
                q.append(v)
        planes.append(q)
    cs, as_ = rgb6_stride(fmt, w)
    data = bytearray()
    for q in planes:
        for y in range(h):
            row = q[y * w:(y + 1) * w]
            rb = bytes(row) if fmt in (A_RGB6, A_RGB6A8) else _pack6_row(row)
            data += rb + bytes(cs - len(rb))
    if fmt in (A_RGB6A8, A_RGB6PA8):
        data += _plane(a, w, h, as_)
    elif fmt == A_RGB6PA1:
        data += _bits(a, w, h, as_)
    return Asset(fmt, w, h, cs, data)


def rgb6_decode(asset):
    """decoded 8-bit (r, g, b, a) lists of a 6-bit asset (tests)."""
    w, h, fmt = asset.w, asset.h, asset.fmt
    cs, as_ = rgb6_stride(fmt, w)
    d = asset.data
    out = []
    for k in range(3):
        base = k * h * cs
        vals = []
        for y in range(h):
            for x in range(w):
                if fmt in (A_RGB6, A_RGB6A8):
                    v = d[base + y * cs + x]
                else:
                    o = base + y * cs + 3 * (x >> 2)
                    v = ((d[o] | d[o + 1] << 8 | d[o + 2] << 16) >> (6 * (x & 3))) & 63
                vals.append(expand6(v))
        out.append(vals)
    ab = 3 * h * cs
    if fmt in (A_RGB6A8, A_RGB6PA8):
        out.append([d[ab + y * as_ + x] for y in range(h) for x in range(w)])
    elif fmt == A_RGB6PA1:
        out.append([255 if d[ab + y * as_ + (x >> 3)] & (0x80 >> (x & 7)) else 0 for y in range(h) for x in range(w)])
    else:
        out.append([255] * (w * h))
    return out


def img_decode(a):
    """8-bit premultiplied (r, g, b, a) lists of any picture asset, as the runtime reads it (img_row / img_px)"""
    if a.fmt not in (A_RGB, A_RGBA):
        return rgb6_decode(a)
    pl = a.h * a.stride
    out = [[a.data[k * pl + y * a.stride + x] for y in range(a.h) for x in range(a.w)] for k in range(3 if a.fmt == A_RGB else 4)]
    return out if a.fmt == A_RGBA else out + [[255] * (a.w * a.h)]


def idx8_asset(w, h, idx):
    s = al16(w)
    return Asset(A_IDX8, w, h, s, _plane(idx, w, h, s))


def pal_asset(colors):
    """colors: list of 0xRRGGBB (1..256); stored twice for rotation without modulo."""
    n = len(colors)
    assert 1 <= n <= 256
    c2 = list(colors) * 2
    r = bytes((c >> 16) & 255 for c in c2)
    g = bytes((c >> 8) & 255 for c in c2)
    b = bytes(c & 255 for c in c2)
    return Asset(A_PAL, n, 1, 2 * n, r + g + b)


def wave_asset(vals):
    n = len(vals)
    assert n and n & (n - 1) == 0 and n <= 32768, 'wave length must be a power of two (<= 32768)'
    return Asset(A_WAVE, n, 1, n, struct.pack('<%db' % n, *vals))


def lut_asset(vals):
    return Asset(A_LUT, len(vals), 1, 4 * len(vals), struct.pack('<%di' % len(vals), *vals))


def str_asset(text):
    b = text.encode('utf-8')
    return Asset(A_STR, len(b), 1, len(b), b)


PART_FMT = '<iiiiiiIIIIBBHIhHHBBHHI'  # format 5: 64 B (V2_SPEC §5.4, ADR-0157)
PART_BYTES = 64
assert struct.calcsize(PART_FMT) == PART_BYTES
# caps (lmx_dp.h DP_PART_*): dp_check and check() refuse past them
PART_MAX_LAYER, PART_MAX_SLIDE, PART_MAX_AREA, PART_FRAME_MAX, PART_FRAMES_MAX, PART_SWAY_MAX = 256, 512, 16384, 16, 64, 32512


def ptab_asset(parts):
    """parts: dicts with x0, y0 (Q16 px), vx, vy (Q16 px/ms), ax, ay (Q24 px/ms^2), phase, period, life, color
    (0xAARRGGBB), shape, env; format 5: sway_amp (Q8 px), sway_inc (angle / ms, 65536 = a turn), sway_ph, nframes
    (default 1), fmode (0 fixed, 1 by age, 2 loop), frame_ms. The builder stores phase mod period and the envelope
    reciprocal."""
    out = b''
    for p in parts:
        period, life = p.get('period', 0), p.get('life', 0)
        phase = p.get('phase', 0)
        if period:
            phase %= period
        rcp = env_rcp(life if life else period)
        out += struct.pack(PART_FMT, p.get('x0', 0), p.get('y0', 0), p.get('vx', 0), p.get('vy', 0), p.get('ax', 0),
                           p.get('ay', 0), phase, period, life, p.get('color', 0xFFFFFFFF), p.get('shape', 0),
                           p.get('env', 0), rcp >> 32, rcp & 0xFFFFFFFF, p.get('sway_amp', 0),
                           p.get('sway_inc', 0) & 0xFFFF, p.get('sway_ph', 0) & 0xFFFF, p.get('nframes', 1),
                           p.get('fmode', 0), p.get('frame_ms', 0), 0, 0)
    return Asset(A_PTAB, len(parts), 1, PART_BYTES, out)


def sheet_asset(fw, fh, frames):
    """COV8 sprite sheet for particles: frames (list of fw*fh coverage lists) stacked vertically, aux = fh."""
    a = [v for f in frames for v in f]
    s = al16(fw)
    return Asset(A_COV8, fw, fh * len(frames), s, _plane(a, fw, fh * len(frames), s), aux_val=fh)


def rgba_sheet_asset(fw, fh, frames):
    """premultiplied RGBA sprite sheet for particles (format 5): frames = lists of fw*fh (r, g, b, a) straight-alpha
    pixels, stacked vertically, aux = fh, no span table."""
    px = [q for f in frames for q in f]
    h = fh * len(frames)
    r, g, b, a = ([q[k] for q in px] for k in range(4))
    s = rgba_asset(fw, h, r, g, b, a, spans=False)
    s.aux_val = fh
    return s


def _atlas(h, glyphs, one_bit):
    glyphs = sorted(glyphs, key=lambda g: g[0])
    sw = sum(g[1] for g in glyphs) or 1
    if one_bit:
        s = al4((sw + 7) // 8)
        strip = bytearray(h * s)
    else:
        s = al16(sw)
        strip = bytearray(h * s)
    entries = []
    x = 0
    for cp, w, adv, cov in glyphs:
        for yy in range(h):
            for xx in range(w):
                v = cov[yy * w + xx]
                if one_bit:
                    if v:
                        strip[yy * s + ((x + xx) >> 3)] |= 0x80 >> ((x + xx) & 7)
                else:
                    strip[yy * s + x + xx] = v
        entries.append((cp, x, w, adv))
        x += w
    pre = b''.join(struct.pack('<I', e[0]) for e in entries) + b''.join(struct.pack('<HBB', e[1], e[2], e[3]) for e in entries)
    return Asset(A_ATLAS1 if one_bit else A_ATLAS, sw, h, s, strip, pre=pre, aux_val=len(entries))


def atlas_asset(h, glyphs, one_bit=None):
    """glyphs: list of (codepoint, w, adv, coverage list w*h); sorted by code point here. Glyph 0 = fallback.
    one_bit: None = automatic (ATLAS1 when every coverage value is 0 or 255), False = COV8 strip (ATLAS)."""
    if one_bit is None:
        one_bit = all(v in (0, 255) for g in glyphs for v in g[3])
    return _atlas(h, glyphs, one_bit)


class Font:
    """Glyph source for text layers. glyphs: (codepoint, w, adv, coverage list w*h). The atlas written into the file
    holds each glyph used by any text layer of the program once (1-bit when every coverage value is 0 or 255); a live
    text layer (slot) pulls in every glyph. Missing characters use the fallback glyph (lowest code point)."""

    def __init__(self, h, glyphs):
        self.h = h
        self.glyphs = {g[0]: (g[1], g[2], list(g[3])) for g in glyphs}
        self.fallback = min(self.glyphs)
        self.one_bit = all(v in (0, 255) for g in glyphs for v in g[3])
        self.used, self.all, self.frozen = set(), False, None
        self.asset = _FontAtlas(self)

    def glyph_of(self, ch):
        cp = ord(ch)
        return cp if cp in self.glyphs else self.fallback

    def width(self, text):
        return sum(self.glyphs[self.glyph_of(c)][1] for c in text)

    def freeze(self):
        if self.frozen is None:
            cps = sorted(self.glyphs) if self.all else sorted(self.used | {self.fallback})
            self.frozen = cps
            self.index = {cp: i for i, cp in enumerate(cps)}
            self.asset.real = _atlas(self.h, [(cp,) + tuple(self.glyphs[cp]) for cp in cps], self.one_bit)
        return self.frozen


class _FontAtlas(Asset):
    def __init__(self, font):
        self.font, self.real = font, None
        self.fmt = A_ATLAS1 if font.one_bit else A_ATLAS
        self.w, self.h, self.stride, self.flags = 1, font.h, 1, 0

    def encode(self):
        self.font.freeze()
        a = self.real
        self.w, self.stride = a.w, a.stride
        return a.encode()


class _Layout(Asset):
    """GLAYOUT: n x {u16 glyph index, i16 x}, aux = ink width (every glyph inside [x_0, x_0 + aux))."""

    def __init__(self, font, cps, xs, width):
        self.font, self.cps, self.xs, self.width = font, cps, xs, width
        self.fmt, self.w, self.h, self.stride, self.flags = A_GLAYOUT, max(1, len(cps)), 1, 4, 0

    def encode(self):
        self.font.freeze()
        cps = self.cps or [self.font.fallback]
        xs = self.xs or [-32768]
        width = self.width if self.cps else self.font.glyphs[self.font.fallback][0]
        data = b''.join(struct.pack('<Hh', self.font.index[cp], x) for cp, x in zip(cps, xs))
        return Asset(A_GLAYOUT, len(cps), 1, 4, data, aux_val=width).encode()


def text_layer(slide, font, text, box, align='left', color=0xFFFFFF, slot=None, blend=B_OVER, flags=0, cmap=None,
               wave=None, params=None, **kw):
    """GLYPH layer: static text laid out once here (positions baked, glyphs blitted from the shared 1-bit atlas) or,
    with slot=k, live text from text slot k. align: 'left' | 'center' | 'right' within the box. cmap: RGB colour map
    (as COVMAP, ref1); wave: WAVE asset for ROWOFF/COLOFF; mask=..., mask_xy=... and any layer() argument pass through."""
    prm = {K0: color}
    prm.update(params or {})
    bw = box[2] - box[0]
    if slot is not None:
        font.all = True
        fl = flags | (LF_ALIGN_C if align == 'center' else LF_ALIGN_R if align == 'right' else 0)
        L = slide.layer(KIND_GLYPH, box=box, blend=blend, flags=fl, refs=[font.asset, cmap, None, wave], aux0=slot,
                        params=prm, **kw)
        return L
    cps = [font.glyph_of(c) for c in text]
    font.used.update(cps)
    width = sum(font.glyphs[cp][1] for cp in cps)
    off = (bw - width) // 2 if align == 'center' else bw - width if align == 'right' else 0
    xs, x = [], off
    for cp in cps:
        xs.append(max(-32768, min(32767, x)))
        x += font.glyphs[cp][1]
    ink = max([x_ + font.glyphs[cp][0] for x_, cp in zip(xs, cps)] + [xs[0] if xs else 0]) - (xs[0] if xs else 0)
    lay = _Layout(font, cps, xs, min(ink, 32767))
    return slide.layer(KIND_GLYPH, box=box, blend=blend, flags=flags, refs=[font.asset, cmap, lay, wave],
                       aux0=AUX_LAYOUT, params=prm, **kw)


# ------------------------------------------------------------------ program
class Layer:
    def __init__(self, slide, kind, box, blend, flags, refs, params, aux0, aux1, mask, mask_xy, t_start, loop_ms,
                 t_static, extra_bytes):
        self.slide, self.kind, self.box, self.blend, self.flags = slide, kind, box, blend, flags
        self.refs = (list(refs) + [None] * 4)[:4]
        self.p = [0, 0, 255, 1] + [0] * 8
        for k, v in (params or {}).items():
            self.p[k] = v
        self.aux0, self.aux1, self.mask, self.mask_xy = aux0, aux1, mask, mask_xy
        self.t_start, self.loop_ms, self.t_static, self.extra_req = t_start, loop_ms, t_static, extra_bytes
        self.segs, self.binds = [], []
        self.rate = None  # PARTICLES: frame interval while shown (layer(frame_ms=...)), default 16

    def anim(self, param, t0, t1, v0, v1, ease=EASE_LINEAR):
        assert t1 > t0 and t1 - t0 <= SEG_MAX_DUR
        self.segs.append((param, ease, t0, t1, int(v0), int(v1)))
        return self

    def bind(self, param, slot, mul=65536, add=0, lo=-2**31, hi=2**31 - 1, lut=None):
        self.binds.append((param, slot, 1 if lut else 0, mul, add, lo, hi, lut))
        return self

    # ---- derived (compiler-proved) information
    def sorted_segs(self):
        return sorted(self.segs, key=lambda q: (q[0], q[2]))

    def computed_t_static(self):
        if self.loop_ms:
            return T_NEVER
        return max([q[3] for q in self.segs] + [0])

    def wakes(self):
        """layer-time intervals [a, b) that contain every time at which a parameter can change (merged, sorted)."""
        iv = []
        for param, ease, t0, t1, v0, v1 in self.segs:
            if ease == EASE_STEP:
                iv += [(t0, t0 + 1), (t1, t1 + 1)]
            else:
                iv.append((t0, t1 + 1))
        if self.loop_ms:
            iv = [(a, min(b, self.loop_ms)) for a, b in iv if a < self.loop_ms]
            if self.segs:
                iv.append((0, 1))  # the wrap from loop_ms - 1 to 0
        iv.sort()
        out = []
        for a, b in iv:
            if out and a <= out[-1][1]:
                out[-1] = (out[-1][0], max(out[-1][1], b))
            else:
                out.append((a, b))
        return [(min(a, T_NEVER), min(b, T_NEVER)) for a, b in out]

    def frame_ms(self, pdp):
        """frame interval this layer needs while it animates (V2_SPEC §4.3)."""
        if self.kind == KIND_NATIVE:
            st = pdp.natives[self.aux0][5]
            return max(1, min(1000, st or 16))
        if self.kind == KIND_PARTICLES:
            return max(1, min(1000, self.rate or 16))
        best = 1000
        for param, ease, t0, t1, v0, v1 in self.segs:
            if ease == EASE_STEP:
                continue
            d = abs(v1 - v0)
            if param == P_ALPHA:
                d = (d + 3) // 4
            if param in (P_X, P_Y, P_ALPHA):
                best = min(best, (t1 - t0) // max(1, d))
            elif d:
                best = min(best, 16)
        return max(1, min(1000, best))

    def geometry_windows(self):
        """[(t_valid, t_end, params)]: the slide-time windows [t_valid, t_end) in which no geometry segment is active, so
        the geometry params hold one value (V2_SPEC §4.2): before the first one starts (base params), between two and
        after the last (end values). Empty if a geometry param is bound to live data or a looping layer animates it."""
        geo = {P_X, P_Y, P_ALPHA, P_VIS}
        if self.kind == KIND_INDEXED and not self.flags & LF_WRAP:
            geo.add(K0)
        if self.kind in (KIND_SPRITE, KIND_COVMAP):
            geo |= {P_SX, P_SY}
        if any(b[0] in geo for b in self.binds):
            return []
        busy = sorted((q[2], q[3]) for q in self.segs if q[0] in geo)
        if busy and self.loop_ms:
            return []
        merged = []
        for a, b in busy:
            if merged and a <= merged[-1][1]:
                merged[-1][1] = max(merged[-1][1], b)
            else:
                merged.append([a, b])
        ends = [None] + [b for _, b in merged]          # layer time a gap starts at (None: before the clock starts)
        starts = [a for a, _ in merged] + [None]        # layer time it ends at (None: never)
        out = []
        for a, b in zip(ends, starts):
            tv = 0 if a is None else min(T_NEVER, self.t_start + a)
            te = T_NEVER if b is None else min(T_NEVER, self.t_start + b)
            if tv < te:
                out.append((tv, te, self.held_params(a)))
        return out

    def held_params(self, lt):
        """params at layer time lt when no segment is active there (lt None: before the layer clock starts)"""
        P = list(self.p)
        if lt is not None:
            for q in self.sorted_segs():  # (param, t0) order: the last segment started by lt wins
                if q[2] <= lt:
                    P[q[0]] = q[5]
        return P


class Slide:
    def __init__(self, pdp, dur_ms, overlap_ms, flags):
        self.pdp, self.dur, self.overlap, self.flags = pdp, dur_ms, overlap_ms, flags
        self.layers = []

    def layer(self, kind, box=None, blend=B_OVER, flags=0, refs=(), params=None, aux0=0, aux1=0, mask=None,
              mask_xy=(0, 0), t_start=0, loop_ms=0, t_static=T_NEVER, extra_bytes=None, frame_ms=None):
        box = box or (0, 0, self.pdp.w, self.pdp.h)
        L = Layer(self, kind, box, blend, flags, refs, params, aux0, aux1, mask, mask_xy, t_start, loop_ms, t_static,
                  extra_bytes)
        L.rate = frame_ms
        self.layers.append(L)
        return L

    def text_layer(self, font, text, box=None, align='left', color=0xFFFFFF, **kw):
        return text_layer(self, font, text, box or (0, 0, self.pdp.w, self.pdp.h), align, color, **kw)


def _pclamp(v):
    return max(-(1 << 24), min(1 << 24, v))


class Pdp:
    def __init__(self, w, h, band_rows=16, bg=0x000000, draw_lists=True, lead_ms=0):
        self.w, self.h, self.band_rows, self.bg = w, h, min(band_rows, h), bg
        self.lead_ms = lead_ms
        self.slides, self.globals, self.eases = [], [], []
        self.n_text, self.text_bytes, self.n_values = 0, 0, 0
        self.names = {}  # name -> (kind, slot): the header's name table (dp_slot_by_name)
        self.buffers, self.natives = [], []
        self.live = []       # CR-12 VIDEO / STREAM entries: (kind, flags, buffer, size, id, bg)
        self.ext_files = {}  # after build: LMA1 file name (16 hex) -> bytes
        self.draw_lists = draw_lists
        self.scene_tr = 0  # scene transition flags (scene_tr_pack): 0 = on, at the end, 500 ms
        self.rowops = HINT_AUTO  # header flags bits 0..1: row-op hint (ADR-0155), HINT_*

    def slide(self, dur_ms, overlap_ms=0, flags=0):
        s = Slide(self, dur_ms, overlap_ms, flags)
        self.slides.append(s)
        return s

    def add_global(self, asset):
        if asset not in self.globals:
            self.globals.append(asset)
        return asset

    def ease(self, table257):
        assert len(table257) == 257
        self.eases.append(list(table257))
        return 2 + len(self.eases) - 1

    def text_slots(self, n, max_bytes, names=()):
        """names: the field name of each slot (slot i = names[i]; None or '' = unnamed)."""
        self.n_text, self.text_bytes = n, max_bytes
        self._name(names, NAME_TEXT, n)

    def value_slots(self, n, names=()):
        self.n_values = n
        self._name(names, NAME_VALUE, n)

    def _name(self, names, kind, n):
        assert len(names) <= min(n, 256), 'names: more names than slots (a slot number is a byte)'
        for slot, nm in enumerate(names):
            if nm:
                if nm in self.names:
                    raise ValueError('slot name %r used twice' % nm)
                self.names[nm] = (kind, slot)

    def buffer(self, fmt, w, h, pal=None):
        assert fmt in (A_RGB, A_IDX8)
        if pal is not None and pal not in self.globals:
            self.add_global(pal)
        self.buffers.append((fmt, w, h, pal))
        return len(self.buffers) - 1

    def live_source(self, kind, buffer, fit=FIT_COVER, loop=False, bg=0, size=0, ident=bytes(8)):
        """CR-12 VIDEO (an LMV1 file of size bytes, id = 8 bytes of its SHA-256) or STREAM (size 0) drawn by the host
        into RGB buffer slot `buffer` (a BUFFER layer reads it). Returns the ext entry (after the images)."""
        assert kind in (EXT_VIDEO, EXT_STREAM) and fit in (FIT_COVER, FIT_CONTAIN, FIT_FILL) and len(ident) == 8
        assert (size > 0) == (kind == EXT_VIDEO) and not (loop and kind == EXT_STREAM) and 0 <= bg <= 0xFFFFFF
        self.live.append((kind, fit | (EXT_LOOP if loop else 0), buffer, size, bytes(ident), bg))
        return len(self.live) - 1

    def externalize(self, min_payload=0, bits=8):
        """Every image read only as ref[0] of SPRITE / AFFINE / TILEMAP (in formats all its uses accept) whose payload
        is at least min_payload bytes becomes an ExtImage (its own LMA1 file). Returns how many."""
        uses = {}
        for s in self.slides:
            for L in s.layers:
                for k, a in enumerate(L.refs):
                    if a is not None:
                        uses.setdefault(id(a), [a, set(IMG_FMTS)])
                        ok = EXT_USES.get(L.kind, ()) if k == 0 else ()
                        uses[id(a)][1] &= set(ok)
                for a in [L.mask] + [b[7] for b in L.binds]:
                    if a is not None:
                        uses.setdefault(id(a), [a, set()])[1].clear()
        for _, _, _, pal in self.buffers:
            if pal is not None:
                uses.setdefault(id(pal), [pal, set()])[1].clear()
        new, byname = {}, {}  # same content: one entry, one file
        for k, (a, fmts) in uses.items():
            if not isinstance(a, ExtImage) and a.fmt in fmts and len(Asset(a.fmt, a.w, a.h, a.stride, a.data, a.pre,
                                                                         a.aux_val).encode()) >= min_payload:
                x = ExtImage(a, bits)
                new[k] = byname.setdefault(x.name, x)
        for s in self.slides:
            for L in s.layers:
                if id(L.refs[0]) in new:
                    L.refs[0] = new[id(L.refs[0])]
        self.globals = [a for a in self.globals if id(a) not in new]
        return len(new)

    def pick_formats(self):
        """flux 1.6.1 lot E: cheaper formats for the pictures stored in the file, same pixels (external ones keep theirs).
        Only pictures read as nothing but ref[0] of SPRITE / AFFINE layers:
        - every use ADD without a mask (blend_span adds r, g, b, never reads alpha): the alpha plane goes (RGB6A8 -> RGB6,
          RGB6PA8 / RGB6PA1 -> RGB6P, RGBA -> RGB); not an RGBA with a span table (the spans skip columns);
        - some use AFFINE: RGB6 / RGB6A8 -> RGB / RGBA of the bytes img_px expands to (same size, no expand per pixel;
          dp_check holds expand6(c) <= a, so the RGBA is premultiplied);
        - else opaque, <= 256 colours, every use a plain SPRITE (no source offset, row / column displacement, colour
          map), fewer bytes: the layers become INDEXED (IDX8 + PAL, scale K0 = 1, rotation K1 = 0).
        Assets change in place (every holder sees the new one). Call after externalize(), before build(). Returns how
        many changed."""
        uses = {}  # bytes -> [the objects, the layers that read them (None: any other use)]: one choice for equal bytes

        def use(a, L):
            if type(a) is Asset:
                u = uses.setdefault(a.encode(), [[], []])
                u[0] += [] if any(x is a for x in u[0]) else [a]
                u[1].append(L)
        for s in self.slides:
            for L in s.layers:
                for k, a in enumerate(L.refs):
                    use(a, L if k == 0 and L.kind in (KIND_SPRITE, KIND_AFFINE) else None)
                for a in [L.mask] + [b[7] for b in L.binds]:
                    use(a, None)
        for _, _, _, pal in self.buffers:
            use(pal, None)
        fixed = (P_SX, P_SY, K0, K1)
        n = 0
        for objs, Ls in uses.values():
            a = objs[0]
            if None in Ls or a.fmt not in IMG_FMTS:
                continue
            w, h, s = a.w, a.h, al16(a.w)
            r, g, b, al = img_decode(a)
            opaque = a.fmt in OPAQUE_FMTS or (a.spans is None and all(L.blend == B_ADD and L.mask is None for L in Ls))
            new = None
            if any(L.kind == KIND_AFFINE for L in Ls):  # AFFINE takes RGB, RGBA, RGB6, RGB6A8: never packed
                pl = (r, g, b) if opaque else (r, g, b, al)
                new = Asset(A_RGBA if len(pl) == 4 else A_RGB, w, h, s, b''.join(_plane(p, w, h, s) for p in pl))
            elif opaque and a.fmt not in OPAQUE_FMTS:
                new = rgb_asset(w, h, r, g, b) if a.fmt == A_RGBA else rgb6_asset(w, h, r, g, b, packed=a.fmt != A_RGB6A8)
            cols = sorted(set(zip(r, g, b)))
            if (opaque and len(cols) <= 256 and all(
                    L.kind == KIND_SPRITE and not L.flags & (LF_ROWOFF | LF_COLOFF | LF_WRAP | LF_IDX0T) and
                    L.refs[1:] == [None] * 3 and L.p[P_SX] == L.p[P_SY] == 0 and
                    not any(q[0] in fixed for q in L.segs + L.binds) for L in Ls)):
                ix = {c: i for i, c in enumerate(cols)}
                idx = idx8_asset(w, h, [ix[c] for c in zip(r, g, b)])
                pal = pal_asset([x << 16 | y << 8 | z for x, y, z in cols])
                if len(idx.encode()) + len(pal.encode()) < len((new or a).encode()):
                    new = idx
                    for L in Ls:
                        L.kind, L.refs[1], L.p[K0], L.p[K1] = KIND_INDEXED, pal, 1, 0
            if new is not None and new.encode() != a.encode():
                for x in objs:
                    x.__dict__.update(new.__dict__)
                n += 1
        return n

    def native(self, name, version, state_size, scratch_px=0, halo_rows=0, step_ms=0, flags=0, source=SRC_NONE):
        self.natives.append((name, version, state_size, scratch_px, halo_rows, step_ms, flags, source))
        return len(self.natives) - 1

    # ---- memory plan (identical to dp_check / pdp.check)
    def _extra(self, L):
        x0, y0, x1, y1 = L.box
        if L.kind == KIND_GLYPH:
            if L.aux0 == AUX_LAYOUT:
                need = 0
            elif L.aux0 == AUX_STR:
                need = 4 + 2 * len(L.refs[2].data.decode('utf-8'))
            else:
                need = 4 + 2 * self.text_bytes
        elif L.kind == KIND_PARTICLES:
            need = 8 * L.refs[0].w
        elif L.kind == KIND_NATIVE:
            need = al16(self.natives[L.aux0][2])  # state (hot); the scratch is cold (_cold)
        else:
            need = 0
        if L.extra_req is not None:
            need = max(need, L.extra_req)
        return al16(need)

    def _cold(self, L):
        """cold RAM of a layer: NATIVE persistent scratch (may live in PSRAM)"""
        if L.kind != KIND_NATIVE:
            return 0
        x0, y0, x1, y1 = L.box
        return al16(self.natives[L.aux0][3] * (x1 - x0) * (y1 - y0))

    def _native_direct(self, L):
        """an OPAQUE native layer that always writes straight into the output (COPY, alpha 255, no mask)."""
        nat = self.natives[L.aux0]
        return (nat[6] & DEFF2_F_OPAQUE and L.blend == B_COPY and L.mask is None and L.p[P_ALPHA] >= 255 and
                not any(q[0] == P_ALPHA for q in L.segs) and not any(b[0] == P_ALPHA for b in L.binds))

    def _band_planes(self):
        planes = 0
        for s in self.slides:
            for L in s.layers:
                if L.kind != KIND_NATIVE or self._native_direct(L):
                    continue
                planes = max(planes, 3 if self.natives[L.aux0][6] & DEFF2_F_OPAQUE else 4)
        return planes

    def _opaque_area(self, L, P):
        """(r0, r1, c0, c1): rows and columns in which the layer, with params P, writes every pixel opaquely; None if
        none. Format 3: any column range (format 2 needed the full panel width)."""
        x0, y0, x1, y1 = L.box
        if L.mask is not None or P[P_VIS] == 0 or P[P_ALPHA] < 255 or L.blend == B_ADD:
            return None
        X, Y = P[P_X], P[P_Y]
        a = L.refs[0]
        c0, c1 = x0, x1
        if L.kind == KIND_SPRITE:
            if a is None or a.fmt not in OPAQUE_FMTS or L.flags & (LF_ROWOFF | LF_COLOFF):
                return None
            ox, oy = _pclamp(x0 + X - P[P_SX]), y0 + Y - P[P_SY]
            c0, c1 = max(x0, ox), min(x1, ox + a.w)
            r0, r1 = max(y0, oy), min(y1, oy + a.h)
        elif L.kind == KIND_INDEXED:
            if L.flags & LF_IDX0T:
                return None
            if L.flags & LF_WRAP:
                r0, r1 = y0, y1
            else:
                s = max(1, min(4096, P[K0]))
                ox, oy = _pclamp(x0 + X), _pclamp(y0 + Y)
                c0, c1 = max(x0, ox), min(x1, _pclamp(ox + a.w * s))
                r0, r1 = max(y0, oy), min(y1, oy + a.h * s)
        elif L.kind == KIND_NOISE:
            r0, r1 = y0, y1
        elif L.kind == KIND_AFFINE:
            if a.fmt not in OPAQUE_FMTS or not L.flags & LF_WRAP:
                return None
            r0, r1 = y0, y1
        elif L.kind == KIND_BUFFER:
            fmt, bw, bh, pal = self.buffers[L.aux0]
            if fmt == A_IDX8 and L.flags & LF_IDX0T:
                return None
            ox, oy = _pclamp(x0 + X), y0 + Y
            c0, c1 = max(x0, ox), min(x1, ox + bw)
            r0, r1 = max(y0, oy), min(y1, oy + bh)
        elif L.kind == KIND_NATIVE:
            if not self.natives[L.aux0][6] & DEFF2_F_OPAQUE:
                return None
            r0, r1 = y0, y1
        else:
            return None
        r0, r1 = max(0, r0), min(self.h, r1)
        c0, c1 = max(0, c0), min(self.w, c1)
        return (r0, r1, c0, c1) if r0 < r1 and c0 < c1 else None

    def _runs(self, s):
        runs = []
        if not self.draw_lists:
            return runs
        for li, L in enumerate(s.layers):
            for tv, te, P in L.geometry_windows():
                ar = self._opaque_area(L, P)
                if ar:
                    runs.append((ar[0], ar[1], li, ar[2], ar[3], tv, te))
        return runs

    def residency(self, rate_bps=PLAN_RATE, margin_ms=PLAN_MARGIN_MS, budget=None, fill=False, z=None,
                  inflate_rate=PLAN_INFLATE_RATE, lmz=1):
        """CR-14: build() writes the residency plan of the external images (plan_compute); budget: ValueError (PlanError)
        when the plan needs more bytes at once; fill: Belady fills the budget (default: the minimal plan); z: the baker's
        file -> stored bytes (lmz.pick): the pictures it wraps are planned as read wrapped then inflated, but only
        when the target reports lmz >= 2 (ADR-0146); lmz 1 (default): planned as raw"""
        self.plan_opts = dict(rate_bps=rate_bps, margin_ms=margin_ms, budget=budget, fill=fill, z=z,
                              inflate_rate=inflate_rate, lmz=lmz)

    def build(self):
        """the file; with residency(): built twice, the second time with the plan computed from the first (the plan
        changes no offset before it: same slides, same table)"""
        d = self._build()
        self.plan = None
        if getattr(self, 'plan_opts', None):
            o = dict(self.plan_opts)
            z = o.pop('z', None)
            if z and o.get('lmz', 1) >= 2:
                o['stored'] = {n: len(s) for n, s in ((n, z(b)) for n, b in self.ext_files.items()) if s[:4] == LMZ_MAGIC}
            self.plan = plan_compute(d, **o)
            if self.plan:
                d = self._build(plan_pack(self.plan))
        return d

    def _build(self, plan_blob=b''):
        w, h = self.w, self.h
        ls = al16(w)
        for a in self.globals:
            if isinstance(a, _FontAtlas):
                a.font.freeze()
        for s in self.slides:  # fonts used by text layers are global (shared by every slide)
            for L in s.layers:
                if isinstance(L.refs[0], _FontAtlas):
                    self.add_global(L.refs[0])
        for a in self.globals:
            if isinstance(a, _FontAtlas):
                a.font.freeze()
        band_planes = self._band_planes() if self.natives else 0
        # CR-12: external images in first-use order (slide, layer), then the live sources; stubs are global assets
        images = []
        for s in self.slides:
            for L in s.layers:
                for k, a in enumerate(L.refs + [L.mask] + [b[7] for b in L.binds]):
                    if isinstance(a, ExtImage):
                        if k != 0 or a.fmt not in EXT_USES.get(L.kind, ()):
                            raise ValueError('an external image is only ref[0] of SPRITE / AFFINE / TILEMAP')
                        if a not in images:
                            a.index = len(images)
                            images.append(a)
        for _, _, _, pal in self.buffers:
            if isinstance(pal, ExtImage):
                raise ValueError('an external image is only ref[0] of SPRITE / AFFINE / TILEMAP')
        n_ext = len(images) + len(self.live)
        if n_ext > MAX_EXT:
            raise ValueError('%d external assets (max %d)' % (n_ext, MAX_EXT))
        for a in images:
            self.add_global(a)
        # flux 1.6.1 lot E: assets with the same bytes are stored once; a slide-local one used by several slides is global
        uses, gids = {}, {id(a) for a in self.globals}
        for si, s in enumerate(self.slides):
            for L in s.layers:
                for a in L.refs + [L.mask] + [b[7] for b in L.binds]:
                    if a is not None and id(a) not in gids:
                        uses.setdefault(a.encode(), (a, set()))[1].add(si)
        for a, sl_ in uses.values():
            if len(sl_) > 1:
                self.add_global(a)
        self.ext_files = {a.name: a.lma for a in images}
        ext_slices = [sorted({L.refs[0].index for L in s.layers if isinstance(L.refs[0], ExtImage)}) for s in self.slides]
        # fixed part
        fx = {}
        off = 0
        fx['line'] = off; off += 4 * ls
        fx['band'] = off; off += band_planes * ls * self.band_rows
        fx['dirty'] = off; off += al16(4 * ((h + 31) // 32))
        fx['rows'] = off; off += al16(2 * h)
        fx['spans'] = off; off += al16(4 * ((h + SPAN_ROWS - 1) // SPAN_ROWS))
        fx['text'] = off; off += al16(self.n_text * (8 + al4(self.text_bytes)))
        fx['values'] = off; off += al16(self.n_values * 8)
        fixed_bytes = off
        buf_offs, coff = [], 0  # buffers live in the cold block
        for fmt, bw, bh, pal in self.buffers:
            buf_offs.append(coff)
            coff += al16((3 if fmt == A_RGB else 1) * bh * al16(bw))
        cold_fixed = coff
        # global part
        n = len(self.slides)
        assert n >= 1
        sdir_off = HDR
        ease_off = al16(sdir_off + 32 * n)
        bdir_off = al16(ease_off + 257 * 4 * len(self.eases))
        ndir_off = al16(bdir_off + 16 * len(self.buffers))
        names_off = al16(ndir_off + 64 * len(self.natives))
        names = sorted((name_hash(nm), k, s, nm) for nm, (k, s) in self.names.items())
        for a, b in zip(names, names[1:]):
            if a[0] == b[0]:
                raise ValueError('slot names %r and %r have the same hash' % (a[3], b[3]))
        g_off = al16(names_off + 8 * len(names))
        gblob = bytearray()
        gref, gkey = {}, {}  # id -> ref; bytes -> ref
        for a in self.globals:
            b = a.encode()
            if b not in gkey:
                gkey[b] = REF_GLOBAL | (g_off + len(gblob))
                gblob += b
            gref[id(a)] = gkey[b]
        ext_off, ext_tab = 0, b''
        if n_ext:
            ext_off = al16(g_off + len(gblob))
            tab = bytearray()
            for a in images:
                tab += struct.pack(EXT_FMT, EXT_IMAGE, 0, 0, 0, len(a.lma), a.id, struct.unpack_from('<I', a.lma, 4)[0],
                                   gref[id(a)] & ~REF_GLOBAL)
            for kind, fl, buf, size, ident, bg in self.live:
                tab += struct.pack(EXT_FMT, kind, fl, buf, 0, size, ident, 0, bg)
            first = 0
            for sl_ in ext_slices:
                tab += struct.pack('<HH', first, len(sl_))
                first += len(sl_)
            for sl_ in ext_slices:
                tab += struct.pack('<%dH' % len(sl_), *sl_)
            ext_tab = bytes(tab) + bytes(-len(tab) % 4) + plan_blob
        global_end = al16((ext_off + len(ext_tab)) if n_ext else g_off + len(gblob))
        # slides
        chunks, sarena, scold = [], [], []
        for si, s in enumerate(self.slides):
            nl = len(s.layers)
            local, lref, lkey = bytearray(), {}, {}
            segs, binds, lrecs, wakes = [], [], [], []
            arena = al16(LST_BYTES * nl) + al16(8 * len(ext_slices[si]))  # layer states, CR-12 pointer slots, extras
            cold = 0
            pending = []

            def want(a):
                if a is None:
                    return
                if id(a) in gref or id(a) in lref:
                    return
                b = a.encode()
                if b in gkey:
                    gref[id(a)] = gkey[b]
                    return
                if b not in lkey:
                    lkey[b] = None
                    pending.append(b)
                lref[id(a)] = b
            for L in s.layers:
                for a in L.refs:
                    want(a)
                want(L.mask)
                for b in L.binds:
                    want(b[7])
            nseg = sum(len(L.segs) for L in s.layers)
            nbind = sum(len(L.binds) for L in s.layers)
            lwakes = [L.wakes() for L in s.layers]
            nwake = sum(len(x) for x in lwakes)
            runs = self._runs(s)
            layers_off = 32
            segs_off = layers_off + 128 * nl
            binds_off = segs_off + SEG_BYTES * nseg
            wakes_off = binds_off + 24 * nbind
            runs_off = wakes_off + 8 * nwake
            assets_base = al16(runs_off + RUN_BYTES * len(runs))
            for b in pending:
                lkey[b] = assets_base + len(local)
                local += b

            def ref(a):
                if a is None:
                    return 0
                return gref[id(a)] if id(a) in gref else lkey[lref[id(a)]]
            for li, L in enumerate(s.layers):
                ex = self._extra(L)
                eoff = arena if ex else 0
                arena += ex
                cx = self._cold(L)
                cxo = cold if cx else 0
                cold += cx
                sg = L.sorted_segs()
                seg_first = len(segs)
                segs += sg
                bind_first = len(binds)
                binds += L.binds
                wake_first = len(wakes)
                wakes += lwakes[li]
                lrecs.append((L, eoff, ex, seg_first, len(sg), bind_first, len(L.binds), wake_first, len(lwakes[li]), cxo))
            ch = bytearray(struct.pack('<HHHHIIIIHHI', nl, nseg, nbind, 0, layers_off, segs_off, binds_off, wakes_off,
                                       nwake, len(runs), runs_off))
            for L, eoff, ex, sf, sc, bf, bc, wf, wc, cxo in lrecs:
                x0, y0, x1, y1 = L.box
                ts = L.computed_t_static()
                ch += struct.pack(LAYER_FMT, L.kind, L.blend, L.flags, x0, y0, x1, y1, L.aux0, L.aux1,
                                  *[ref(a) for a in L.refs], ref(L.mask), L.mask_xy[0], L.mask_xy[1], L.t_start,
                                  L.loop_ms, ts, sf, sc, bf, bc, eoff, *[int(v) for v in L.p], ex, wf, wc,
                                  L.frame_ms(self), 0, cxo)
            for q in segs:
                rcp, sh = seg_rcp(q[3] - q[2])
                ch += struct.pack(SEG_FMT, q[0], q[1], sh, rcp >> 32, q[2], q[3], q[4], q[5], rcp & 0xFFFFFFFF)
            for b in binds:
                ch += struct.pack('<BBBBiiiiI', b[0], b[1], b[2], 0, b[3], b[4], b[5], b[6], ref(b[7]))
            for a, b in wakes:
                ch += struct.pack('<II', a, b)
            for y0, y1, li, rx0, rx1, tv, te in runs:
                ch += struct.pack(RUN_FMT, y0, y1, li, rx0, rx1, 0, tv, te)
            ch += bytes(assets_base - len(ch))
            ch += local
            chunks.append(pad16(bytes(ch)))
            sarena.append(arena)
            scold.append(cold)
        # memory plan: max over slides that can be live together
        arena_bytes, cold_arena = max(sarena), max(scold)
        for i in range(n):
            j = (i + 1) % n
            if self.slides[i].overlap > 0:
                arena_bytes = max(arena_bytes, sarena[i] + sarena[j])
                cold_arena = max(cold_arena, scold[i] + scold[j])
        hot = CTX_BYTES + fixed_bytes + arena_bytes
        cold_bytes = cold_fixed + cold_arena
        ram = hot + cold_bytes
        # layout
        out = bytearray(global_end)
        coff = global_end
        start = 0
        dirs = []
        for i, s in enumerate(self.slides):
            assert s.dur > s.overlap >= 0
            dirs.append((coff, len(chunks[i]), start, s.dur, s.overlap, sarena[i], s.flags, scold[i]))
            coff += len(chunks[i])
            start += s.dur - s.overlap
        period = start
        for i, d in enumerate(dirs):
            struct.pack_into(SDIR_FMT, out, sdir_off + 32 * i, *d)
        for k, e in enumerate(self.eases):
            struct.pack_into('<257i', out, ease_off + 1028 * k, *e)
        for k, (fmt, bw, bh, pal) in enumerate(self.buffers):
            struct.pack_into('<BxHHHII', out, bdir_off + 16 * k, fmt, bw, bh, al16(bw), gref[id(pal)] if pal else 0,
                             buf_offs[k])
        for k, (name, ver, ss, sp, halo, step, fl, src) in enumerate(self.natives):
            struct.pack_into('<32s16sIHHHBB4x', out, ndir_off + 64 * k, name.encode(), ver.encode(), ss, sp, halo, step,
                             fl, src)
        for k, (hs, kind, slot, _) in enumerate(names):
            struct.pack_into('<IBBH', out, names_off + 8 * k, hs, kind, slot, 0)
        out[g_off:g_off + len(gblob)] = gblob
        out[ext_off:ext_off + len(ext_tab)] = ext_tab
        for c in chunks:
            out += c
        size = len(out)
        _need(self.rowops in ROWOPS_HINTS.values(), 'row-op hint %r' % self.rowops)
        struct.pack_into(HDR_FMT, out, 0, MAGIC, 0, VERSION, HDR, size, w, h, self.band_rows, self.rowops,
                         ram, fixed_bytes, arena_bytes, global_end, n, len(self.eases), sdir_off, ease_off, period,
                         self.n_text, self.text_bytes, self.n_values, len(self.buffers), bdir_off, len(self.natives),
                         band_planes, ndir_off, self.bg, fx['line'], fx['band'], fx['dirty'], fx['text'], fx['values'],
                         fx['rows'], hot, cold_bytes, cold_fixed, cold_arena, self.lead_ms, fx['spans'], names_off,
                         len(names), self.scene_tr, ext_off, n_ext, 0)
        struct.pack_into('<I', out, 4, zlib.crc32(bytes(out[8:])) & 0xFFFFFFFF)
        return bytes(out)


# ------------------------------------------------------------------ reader / checker
HDR_FIELDS = ('magic crc32 version header_bytes file_size w h band_rows flags ram_bytes fixed_bytes arena_bytes '
              'global_end n_slides n_ease slide_dir_off ease_off period_ms n_text text_bytes n_values n_buffers '
              'buffer_dir_off n_natives band_planes native_dir_off bg fx_line fx_band fx_dirty fx_text fx_values '
              'fx_rows hot_bytes cold_bytes cold_fixed cold_arena lead_ms fx_spans names_off n_names scene_tr ext_off '
              'n_ext ext_rsv').split()
HDR_FMT = '<IIHHIHHHHIIIIHHIIIHHHHIHHIIIIIIIIIIIIIIIHHIHH'
LAYER_FMT = '<BBHhhhhHH4IIhhIIIHHHHI12iIHHHHI'
SEG_FMT = '<BBBBIIiiI'
CHUNK_FMT = '<HHHHIIIIHHI'
SDIR_FMT = '<IIIIIIII'
RUN_FMT = '<HHHHHHII'  # y0, y1, layer, x0, x1, 0, t_valid, t_end
RUN_BYTES = 20


def name_hash(name):
    """FNV-1a 32 of the UTF-8 name, 0 mapped to 1 (lmx_dp.h dp_name_hash; the script VM hashes fields the same way)."""
    h = 2166136261
    for c in name.encode('utf-8'):
        h = ((h ^ c) * 16777619) & 0xFFFFFFFF
    return h or 1


def names(d):
    """The name table: [(hash, kind, slot)]."""
    H = parse_header(d)
    return [struct.unpack_from('<IBBH', d, H['names_off'] + 8 * k)[:3] for k in range(H['n_names'])]


def parse_header(d):
    return dict(zip(HDR_FIELDS, struct.unpack_from(HDR_FMT, d, 0)))


class CheckError(Exception):
    pass


def check(d):
    """Full structural validation; returns a list of error strings (empty = valid)."""
    errs = []
    try:
        _check(d, errs)
    except (CheckError, struct.error, IndexError, UnicodeDecodeError, KeyError, ValueError, ZeroDivisionError) as e:
        errs.append('fatal: %s' % e)
    return errs


def _need(c, msg):
    if not c:
        raise CheckError(msg)


def _asset(d, base, end, ref, fmts, where, ext=None):
    """ext: (ext entries, the slide's ext slice) where a CR-12 stub may stand (global part only), else None"""
    _need(ref & 15 == 0, '%s: asset ref not 16-aligned' % where)
    o = base + ref
    _need(base <= o and o + 16 <= end, '%s: asset header outside its part' % where)
    fmt, fl, w, h, stride, doff, aux = struct.unpack_from('<BBHHHII', d, o)
    _need(fmt in fmts, '%s: asset format %d not allowed (%s)' % (where, fmt, fmts))
    is_ext = bool(fl & AF_EXT)
    _need(not is_ext or (ext is not None and base == 0), '%s: external stub where none may stand' % where)
    _need(w >= 1 and h >= 1, '%s: empty asset' % where)
    _need(doff >= 16 and doff % 16 == 0, '%s: data_off' % where)
    # format 4: rows of byte-per-sample pictures start 16-byte aligned (SIMD loads; the file is mapped 16-aligned)
    _need(fmt not in (A_RGB, A_RGBA, A_COV8, A_IDX8, A_ATLAS) or stride % 16 == 0, '%s: stride not a multiple of 16' % where)
    if fmt in (A_RGB, A_RGBA):
        size = (3 if fmt == A_RGB else 4) * h * stride
        _need(stride >= w, '%s: stride' % where)
    elif fmt in (A_RGB6, A_RGB6A8, A_RGB6P, A_RGB6PA8, A_RGB6PA1):
        cs, as_ = rgb6_stride(fmt, w)
        _need(stride == cs, '%s: stride' % where)
        size = 3 * h * cs + h * as_
    elif fmt in (A_COV8, A_IDX8, A_ATLAS):
        size = h * stride
        _need(stride >= w, '%s: stride' % where)
    elif fmt in (A_COV1, A_ATLAS1):
        size = h * stride
        _need(stride >= (w + 7) // 8, '%s: stride' % where)
    elif fmt == A_PAL:
        _need(w <= 256 and h == 1 and stride == 2 * w, '%s: palette shape' % where)
        size = 3 * stride
    elif fmt == A_WAVE:
        _need(w & (w - 1) == 0 and w <= 32768 and h == 1, '%s: wave length must be a power of two' % where)
        size = w
    elif fmt == A_LUT:
        size = 4 * w
    elif fmt == A_PTAB:
        size = PART_BYTES * w
    elif fmt == A_STR:
        size = w
    elif fmt == A_GLAYOUT:
        _need(h == 1 and stride == 4 and aux <= 65535, '%s: layout shape' % where)
        size = 4 * w
    if is_ext:
        ents, sl_ = ext
        _need(fl == AF_EXT and fmt in IMG_FMTS and aux < len(ents), '%s: external stub' % where)
        e = ents[aux]
        _need(e[0] == EXT_IMAGE and e[7] == o and doff + size <= e[4] - LMA_HDR, '%s: stub / ext entry %d' % (where, aux))
        _need(aux in sl_, "%s: ext %d not in the slide's ext list" % (where, aux))
        return dict(fmt=fmt, w=w, h=h, stride=stride, data=None, aux=aux, off=o, flags=fl)
    _need(o + doff + size <= end, '%s: data outside its part' % where)
    _need(fl & ~AF_SPANS == 0, '%s: asset flags' % where)
    if fmt in (A_ATLAS, A_ATLAS1):
        _need(1 <= aux <= 65535 and 16 + 8 * aux <= doff, '%s: atlas tables' % where)
        cps = struct.unpack_from('<%dI' % aux, d, o + 16)
        _need(all(cps[i] < cps[i + 1] for i in range(aux - 1)), '%s: atlas code points not sorted' % where)
        for k in range(aux):
            gx, gw, adv = struct.unpack_from('<HBB', d, o + 16 + 4 * aux + 4 * k)
            _need(gx + gw <= w, '%s: glyph %d outside the strip' % (where, k))
    elif fl & AF_SPANS:
        _need(fmt in (A_RGBA, A_COV8, A_COV1), '%s: span table on format %d' % (where, fmt))
        _need(aux % 4 == 0 and o + aux + 4 * h <= end, '%s: span table' % where)
        for y in range(h):
            x0, x1 = struct.unpack_from('<HH', d, o + aux + 4 * y)
            _need(x0 <= x1 <= w, '%s: span row %d' % (where, y))
    if fmt == A_RGBA:
        pl = h * stride
        for y in range(h):
            for x in range(w):
                q = o + doff + y * stride + x
                a = d[q + 3 * pl]
                _need(d[q] <= a and d[q + pl] <= a and d[q + 2 * pl] <= a, '%s: not premultiplied at %d,%d' % (where, x, y))
    if fmt in (A_RGB6, A_RGB6A8, A_RGB6P, A_RGB6PA8, A_RGB6PA1):
        a6 = Asset(fmt, w, h, stride, d[o + doff:o + doff + size])
        r, g, b, a = rgb6_decode(a6)
        if fmt in (A_RGB6, A_RGB6A8):
            cs = stride
            for k in range(3):
                for y in range(h):
                    _need(max(d[o + doff + k * h * cs + y * cs:o + doff + k * h * cs + y * cs + w]) < 64,
                          '%s: 6-bit sample >= 64' % where)
        if fmt not in (A_RGB6, A_RGB6P):
            _need(all(r[i] <= a[i] and g[i] <= a[i] and b[i] <= a[i] for i in range(w * h)),
                  '%s: 6-bit colour above alpha' % where)
    return dict(fmt=fmt, w=w, h=h, stride=stride, data=o + doff, aux=aux, off=o, flags=fl)


def _check(d, errs):
    _need(len(d) >= HDR, 'file shorter than the header')
    H = parse_header(d)
    _need(H['magic'] == MAGIC, 'magic')
    _need(H['version'] == VERSION, 'version')
    _need(H['header_bytes'] == HDR, 'header_bytes')
    _need(H['file_size'] == len(d), 'file_size %d != %d' % (H['file_size'], len(d)))
    if zlib.crc32(d[8:]) & 0xFFFFFFFF != H['crc32']:
        errs.append('crc32 mismatch')
    w, h = H['w'], H['h']
    _need(1 <= w <= 4096 and 1 <= h <= 4096, 'panel size')
    _need(1 <= H['band_rows'] <= h, 'band_rows')
    _need(H['band_planes'] in (0, 3, 4), 'band_planes')
    _need(H['band_planes'] == 0 or H['n_natives'], 'band_planes without natives')
    ls = al16(w)
    # fixed part layout must be exactly the computed one
    off = 0
    exp = {}
    exp['fx_line'] = off; off += 4 * ls
    exp['fx_band'] = off; off += H['band_planes'] * ls * H['band_rows']
    exp['fx_dirty'] = off; off += al16(4 * ((h + 31) // 32))
    exp['fx_rows'] = off; off += al16(2 * h)
    exp['fx_spans'] = off; off += al16(4 * ((h + SPAN_ROWS - 1) // SPAN_ROWS))
    exp['fx_text'] = off; off += al16(H['n_text'] * (8 + al4(H['text_bytes'])))
    exp['fx_values'] = off; off += al16(H['n_values'] * 8)
    for k, v in exp.items():
        _need(H[k] == v, '%s = %d, expected %d' % (k, H[k], v))
    _need(H['fixed_bytes'] == off, 'fixed_bytes %d, expected %d' % (H['fixed_bytes'], off))
    off = 0  # cold block: buffers
    ge = H['global_end']
    _need(HDR <= ge <= len(d) and ge % 16 == 0, 'global_end')
    n = H['n_slides']
    _need(n >= 1, 'no slides')

    def in_global(o, size, what):
        _need(o % 4 == 0 and HDR <= o and o + size <= ge, '%s outside the global part' % what)
    in_global(H['slide_dir_off'], 32 * n, 'slide directory')
    in_global(H['ease_off'], 1028 * H['n_ease'], 'ease tables') if H['n_ease'] else None
    _need(H['n_buffers'] <= 8, 'more than 8 buffers')
    _need(H['n_natives'] <= 16, 'more than 16 natives')
    if H['n_buffers']:
        in_global(H['buffer_dir_off'], 16 * H['n_buffers'], 'buffer directory')
    if H['n_natives']:
        in_global(H['native_dir_off'], 64 * H['n_natives'], 'native directory')
    _need(H['ext_rsv'] == 0, 'reserved header fields')
    _need(H['flags'] & ~HF_ROWOPS == 0 and H['flags'] & HF_ROWOPS != HF_ROWOPS, 'header flags 0x%x' % H['flags'])
    v = H['scene_tr']
    _need(v == 0 or (v & ~(STR_SET | STR_START | STR_OFF | STR_MS) == 0 and v & STR_SET and v & STR_MS <= STR_MAX_MS and
                     (not v & STR_OFF or (v & (STR_MS | STR_START)) == 0)), 'scene transition flags')
    H['_ext'] = _check_ext_table(d, H, ge, n)
    H['_plan'] = _check_plan(d, H, ge, H['_ext'][0])
    if H['n_names']:
        in_global(H['names_off'], 8 * H['n_names'], 'name table')
        prev = None
        for k in range(H['n_names']):
            hs, kind, slot, rsv = struct.unpack_from('<IBBH', d, H['names_off'] + 8 * k)
            _need(kind in (NAME_TEXT, NAME_VALUE) and rsv == 0, 'name %d kind' % k)
            _need(prev is None or prev < hs, 'name table not sorted by hash (entry %d)' % k)
            _need(slot < (H['n_text'] if kind == NAME_TEXT else H['n_values']), 'name %d slot %d' % (k, slot))
            prev = hs
    for k in range(H['n_buffers']):
        fmt, bw, bh, bs, pref, foff = struct.unpack_from('<BxHHHII', d, H['buffer_dir_off'] + 16 * k)
        _need(fmt in (A_RGB, A_IDX8) and bw >= 1 and bh >= 1 and bs >= bw and bs % 16 == 0, 'buffer %d shape' % k)
        _need(foff == off and foff % 16 == 0, 'buffer %d fixed_off (cold block)' % k)
        off += al16((3 if fmt == A_RGB else 1) * bh * bs)
        if fmt == A_IDX8:
            _need(pref & REF_GLOBAL, 'buffer %d palette must be global' % k)
            pa = _asset(d, 0, ge, pref & ~REF_GLOBAL, (A_PAL,), 'buffer %d palette' % k)
            _need(pa['w'] == 256, 'buffer %d palette must have 256 entries' % k)
    _need(H['cold_fixed'] == off, 'cold_fixed %d, expected %d' % (H['cold_fixed'], off))
    natives = []
    for k in range(H['n_natives']):
        name, ver, ss, sp, halo, step, fl, src = struct.unpack_from('<32s16sIHHHBB4x', d, H['native_dir_off'] + 64 * k)
        _need(b'\0' in name and b'\0' in ver, 'native %d name not terminated' % k)
        _need(src in (SRC_NONE, SRC_COVERAGE, SRC_RGBA) and fl & ~3 == 0, 'native %d flags/source' % k)
        natives.append((ss, sp, halo, step, fl, src))
    # slides
    dirs = [struct.unpack_from(SDIR_FMT, d, H['slide_dir_off'] + 32 * i) for i in range(n)]
    start = 0
    for i, (co, cs, st, dur, ov, ab, fl, cb_) in enumerate(dirs):
        _need(st == start, 'slide %d start_ms %d, expected %d' % (i, st, start))
        _need(dur > ov, 'slide %d overlap >= duration' % i)
        nxt = dirs[(i + 1) % n]
        _need(ov <= nxt[3] - nxt[4] if n > 1 else 2 * ov <= dur, 'slide %d overlap reaches past the next slide' % i)
        start += dur - ov
        _need(start < 0x80000000, 'period too long')
    _need(H['period_ms'] == start and start >= 1, 'period_ms')
    eases = [struct.unpack_from('<257i', d, H['ease_off'] + 1028 * k) for k in range(H['n_ease'])]
    for k, tab in enumerate(eases):
        _need(all(-(1 << 20) <= v <= (1 << 20) for v in tab), 'ease %d out of range' % k)
    sar, sco = [], []
    for i, (co, cs, st, dur, ov, ab, fl, cb_) in enumerate(dirs):
        _need(co % 16 == 0 and co >= ge and co + cs <= len(d) and cs >= 32, 'slide %d chunk outside the file' % i)
        _need(ab % 16 == 0 and cb_ % 16 == 0, 'slide %d arena not 16-aligned' % i)
        _need(fl & ~SF_UNDER == 0, 'slide %d flags' % i)
        _check_slide(d, H, i, co, co + cs, ab, cb_, natives, errs)
        sar.append(ab)
        sco.append(cb_)
    arena, carena = max(sar), max(sco)
    for i in range(n):
        if dirs[i][4] > 0:
            arena = max(arena, sar[i] + sar[(i + 1) % n])
            carena = max(carena, sco[i] + sco[(i + 1) % n])
    _need(H['arena_bytes'] == arena, 'arena_bytes %d, expected %d' % (H['arena_bytes'], arena))
    _need(H['cold_arena'] == carena, 'cold_arena %d, expected %d' % (H['cold_arena'], carena))
    _need(H['hot_bytes'] == CTX_BYTES + H['fixed_bytes'] + arena, 'hot_bytes')
    _need(H['cold_bytes'] == H['cold_fixed'] + carena, 'cold_bytes')
    _need(H['ram_bytes'] == H['hot_bytes'] + H['cold_bytes'], 'ram_bytes')


def _check_ext_table(d, H, ge, n):
    """CR-12 table (mirror of dp_check ck_ext_table); returns (entries, slices)"""
    xo, nx = H['ext_off'], H['n_ext']
    _need((xo == 0) == (nx == 0) and nx <= MAX_EXT, 'ext table: offset / count')
    if not nx:
        return [], [[] for _ in range(n)]
    _need(xo % 4 == 0 and HDR <= xo and xo + 24 * nx + 4 * n <= ge, 'ext table outside the global part')
    ents = [struct.unpack_from(EXT_FMT, d, xo + 24 * e) for e in range(nx)]
    so = xo + 24 * nx
    sls = [struct.unpack_from('<HH', d, so + 4 * i) for i in range(n)]
    tot = 0
    for i, (first, cnt) in enumerate(sls):
        _need(first == tot, 'ext slice %d not back to back' % i)
        tot += cnt
    _need(so + 4 * n + 2 * tot <= ge, 'ext idx outside the global part')
    io = so + 4 * n
    slices = []
    for i, (first, cnt) in enumerate(sls):
        ix = list(struct.unpack_from('<%dH' % cnt, d, io + 2 * first))
        for j, e in enumerate(ix):
            _need(e < nx and ents[e][0] == EXT_IMAGE and (j == 0 or ix[j - 1] < e), 'ext slice %d entry %d' % (i, j))
        slices.append(ix)
    bufs = set()
    for e, (kind, fl, buf, rsv, size, ident, crc, aux) in enumerate(ents):
        _need(rsv == 0, 'ext %d reserved' % e)
        if kind == EXT_IMAGE:
            _need(fl == 0 and buf == 0 and size >= 2 * LMA_HDR and size % 16 == 0, 'ext %d image fields' % e)
            _need(aux % 16 == 0 and HDR <= aux and aux + 16 <= ge, 'ext %d stub outside the global part' % e)
            sfl, saux = struct.unpack_from('<xB10xI', d, aux)
            _need(sfl == AF_EXT and saux == e, 'ext %d: its stub does not name it' % e)
        else:
            _need(kind in (EXT_VIDEO, EXT_STREAM), 'ext %d kind %d' % (e, kind))
            _need(fl & ~(7 if kind == EXT_VIDEO else 3) == 0 and fl & 3 <= FIT_FILL, 'ext %d flags' % e)
            _need(size != 0 if kind == EXT_VIDEO else size == 0, 'ext %d size' % e)
            _need(crc == 0 and aux >> 24 == 0 and buf < H['n_buffers'] and buf not in bufs, 'ext %d live source fields' % e)
            bufs.add(buf)
            _need(d[H['buffer_dir_off'] + 16 * buf] == A_RGB, 'ext %d: buffer %d not RGB' % (e, buf))
    return ents, slices


def check_lma(d):
    """LMA1 file (CR-12): header, CRC, and the payload alone (dp_check_ext); returns a list of errors."""
    errs = []
    try:
        _need(len(d) >= 2 * LMA_HDR and d[:4] == LMA_MAGIC, 'LMA1 magic / length')
        crc, size, kind, bits, rsv = struct.unpack_from('<IIBBH', d, 4)
        _need(size == len(d) and size % 16 == 0 and kind == 1 and rsv == 0, 'LMA1 header')
        _need(zlib.crc32(d[8:]) & 0xFFFFFFFF == crc, 'LMA1 crc32')
        p = bytes(d[LMA_HDR:])
        _need(struct.unpack_from('<B', p, 1)[0] == 0, 'payload flags')
        _asset(p, 0, len(p), 0, IMG_FMTS, 'payload')
    except (CheckError, struct.error, IndexError) as e:
        errs.append('fatal: %s' % e)
    return errs


def _check_slide(d, H, si, cb, ce, ab, cab, natives, errs):
    nl, ns, nb, fl, lo, so, bo, wo, nw, nr, ro = struct.unpack_from(CHUNK_FMT, d, cb)
    _need(lo % 4 == 0 and cb + lo + 128 * nl <= ce, 'slide %d layer table' % si)
    _need(so % 4 == 0 and cb + so + SEG_BYTES * ns <= ce, 'slide %d segment table' % si)
    _need(bo % 4 == 0 and cb + bo + 24 * nb <= ce, 'slide %d bind table' % si)
    _need(wo % 4 == 0 and cb + wo + 8 * nw <= ce, 'slide %d wake table' % si)
    _need(ro % 4 == 0 and cb + ro + RUN_BYTES * nr <= ce, 'slide %d run table' % si)
    ents, slices = H['_ext']
    xs = (ents, slices[si])
    used = al16(LST_BYTES * nl) + al16(8 * len(slices[si]))  # layer states, CR-12 pointer slots
    _need(used <= ab, 'slide %d arena too small for layer states' % si)
    W, Hh = H['w'], H['h']
    ge = H['global_end']
    extras = []
    colds = []
    pslide = [0, 0]  # particles of the slide, their footprint (format 5 caps)
    layers = []

    def asset(ref, fmts, where, ext=False):
        if ref & REF_GLOBAL:
            return _asset(d, 0, ge, ref & ~REF_GLOBAL, fmts, where, xs if ext else None)
        return _asset(d, cb, ce, ref, fmts, where)
    for li in range(nl):
        v = struct.unpack_from(LAYER_FMT, d, cb + lo + 128 * li)
        kind, blend, flags, x0, y0, x1, y1, aux0, aux1 = v[:9]
        refs = v[9:13]
        mref, mx, my, tst, loop, tstat, sf, sc, bf, bc, eoff = v[13:24]
        params = v[24:36]
        ex, wf, wc, fms = v[36:40]
        cold_off = v[41]
        layers.append(v)
        wh = 'slide %d layer %d' % (si, li)
        _need(kind in KIND_NAMES, '%s: kind %d' % (wh, kind))
        _need(kind == KIND_NATIVE or cold_off == 0, '%s: cold_off on a layer without cold RAM' % wh)
        _need(blend <= 2, '%s: blend' % wh)
        _need(flags & ~63 == 0, '%s: flags' % wh)
        _need(0 <= x0 < x1 <= W and 0 <= y0 < y1 <= Hh, '%s: box outside the panel' % wh)
        _need(sf + sc <= ns and bf + bc <= nb and wf + wc <= nw, '%s: segment/bind/wake range' % wh)
        _need(1 <= fms <= 1000, '%s: frame_ms' % wh)
        last = None
        tmax = 0
        for k in range(sf, sf + sc):
            p, e, sh, rh, t0, t1, v0, v1, rl = struct.unpack_from(SEG_FMT, d, cb + so + SEG_BYTES * k)
            _need(p < NPARAM and t1 > t0 and t1 - t0 <= SEG_MAX_DUR and e < 2 + H['n_ease'], '%s: segment %d' % (wh, k))
            _need((rh << 32 | rl, sh) == seg_rcp(t1 - t0), '%s: segment %d reciprocal' % (wh, k))
            _need(last is None or (p, t0) >= last, '%s: segments not sorted by (param, t0)' % wh)
            last = (p, t0)
            tmax = max(tmax, t1)
        _need(tstat == (T_NEVER if loop else tmax), '%s: t_static %d, expected %d' % (wh, tstat, T_NEVER if loop else tmax))
        prev = None
        for k in range(wf, wf + wc):
            a, b = struct.unpack_from('<II', d, cb + wo + 8 * k)
            _need(a < b and (prev is None or a > prev), '%s: wake list not sorted/merged' % wh)
            prev = b
        # every possible change point must be inside the wake list (dp_next_wake must never be late)
        wl = [struct.unpack_from('<II', d, cb + wo + 8 * k) for k in range(wf, wf + wc)]

        def covered(t):
            return any(a <= t < b for a, b in wl)
        for k in range(sf, sf + sc):
            p, e, sh, rh, t0, t1, v0, v1, rl = struct.unpack_from(SEG_FMT, d, cb + so + SEG_BYTES * k)
            if loop and t0 >= loop:
                continue
            pts = ([t0] + ([t1] if not loop or t1 < loop else [])) if e == EASE_STEP else [t0, (t0 + t1) // 2, t1]
            for t in pts:
                if not loop or t < loop:
                    _need(covered(t), '%s: wake list misses t=%d' % (wh, t))
            if e != EASE_STEP:
                _need(any(a <= t0 and (min(t1 + 1, loop) if loop else t1 + 1) <= b for a, b in wl),
                      '%s: wake list misses segment %d' % (wh, k))
        if loop and sc:
            _need(covered(0), '%s: wake list misses the loop wrap' % wh)
        for k in range(bf, bf + bc):
            p, slot, mode, _, mul, add, blo, bhi, lref = struct.unpack_from('<BBBBiiiiI', d, cb + bo + 24 * k)
            _need(p < NPARAM and slot < H['n_values'] and mode <= 1 and blo <= bhi, '%s: bind %d' % (wh, k))
            if mode == 1:
                la = asset(lref, (A_LUT,), wh + ' lut')
                _need(la['w'] == bhi - blo + 1, '%s: lut size' % wh)
        if ex:
            _need(eoff % 16 == 0 and eoff >= used and eoff + ex <= ab, '%s: extra outside the slide arena' % wh)
            extras.append((eoff, eoff + ex))
        if mref:
            asset(mref, (A_COV8, A_COV1), wh + ' mask')
        bw, bh = x1 - x0, y1 - y0
        A = [None] * 4
        if kind in (KIND_SPRITE, KIND_COVMAP):
            A[0] = asset(refs[0], (A_COV8, A_COV1) + (IMG_FMTS if kind == KIND_SPRITE else ()), wh, kind == KIND_SPRITE)
            if refs[1]:
                A[1] = asset(refs[1], (A_RGB,), wh + ' map')
            if flags & (LF_ROWOFF | LF_COLOFF):
                asset(refs[3], (A_WAVE,), wh + ' wave')
        elif kind == KIND_INDEXED:
            A[0] = asset(refs[0], (A_IDX8,), wh)
            A[1] = asset(refs[1], (A_PAL,), wh + ' palette')
            m, n = A[0], A[1]['w']
            for y in range(m['h']):
                row = d[m['data'] + y * m['stride']:m['data'] + y * m['stride'] + m['w']]
                _need(max(row) < n, '%s: index >= palette size' % wh)
        elif kind == KIND_NOISE:
            for k in (0, 1):
                a = asset(refs[k], (A_IDX8,), wh + ' texture')
                _need(a['w'] & (a['w'] - 1) == 0 and a['h'] & (a['h'] - 1) == 0, '%s: texture size not a power of two' % wh)
            _need(asset(refs[2], (A_PAL,), wh + ' palette')['w'] == 256, '%s: noise palette must have 256 entries' % wh)
        elif kind == KIND_PARTICLES:
            pt = asset(refs[0], (A_PTAB,), wh)
            _need(pt['w'] <= PART_MAX_LAYER, '%s: %d particles, at most %d a layer' % (wh, pt['w'], PART_MAX_LAYER))
            _need(ex >= 8 * pt['w'], '%s: extra too small for particles' % wh)
            nfr = farea = 0
            if refs[1]:
                sh_ = asset(refs[1], (A_COV8, A_RGBA), wh + ' sheet')
                _need(sh_['flags'] == 0 and 1 <= sh_['aux'] <= PART_FRAME_MAX and sh_['w'] <= PART_FRAME_MAX and
                      sh_['h'] % sh_['aux'] == 0 and sh_['h'] // sh_['aux'] <= PART_FRAMES_MAX,
                      '%s: sheet frames (w, frame height <= %d, h a multiple of it, <= %d frames, no spans)'
                      % (wh, PART_FRAME_MAX, PART_FRAMES_MAX))
                nfr, farea = sh_['h'] // sh_['aux'], sh_['w'] * sh_['aux']
            for k in range(pt['w']):
                q = struct.unpack_from(PART_FMT, d, pt['data'] + PART_BYTES * k)
                phase, period, life = q[6], q[7], q[8]
                shape, env, amp, nf, fmode, fms = q[10], q[11], q[14], q[17], q[18], q[19]
                L_ = life if life else period
                _need(not period or phase < period, '%s: particle %d phase >= period' % (wh, k))
                _need(q[12] << 32 | q[13] == env_rcp(L_), '%s: particle %d reciprocal' % (wh, k))
                _need(env <= 3 and fmode <= 2 and nf >= 1 and q[20] == 0 and q[21] == 0,
                      '%s: particle %d env / fmode / nframes / reserved' % (wh, k))
                _need(-PART_SWAY_MAX <= amp <= PART_SWAY_MAX, '%s: particle %d sway amplitude' % (wh, k))
                _need(fmode != 1 or L_, '%s: particle %d frames by age without a life or period' % (wh, k))
                _need(fmode != 2 or fms >= 16, '%s: particle %d frame_ms < 16' % (wh, k))
                if shape >= 2:
                    _need(refs[1] and shape - 2 + nf <= nfr, '%s: particle %d frame outside the sheet' % (wh, k))
                else:
                    _need(nf == 1, '%s: particle %d: frames without a sheet shape' % (wh, k))
                pslide[1] += 1 if shape == 0 else 5 if shape == 1 else farea
            pslide[0] += pt['w']
            _need(pslide[0] <= PART_MAX_SLIDE, 'slide %d: %d particles, at most %d a slide' % (si, pslide[0], PART_MAX_SLIDE))
            _need(pslide[1] <= PART_MAX_AREA, 'slide %d: particle footprint %d px, at most %d a slide'
                  % (si, pslide[1], PART_MAX_AREA))
        elif kind == KIND_BUFFER:
            _need(aux0 < H['n_buffers'], '%s: buffer slot' % wh)
        elif kind == KIND_AFFINE:
            a = asset(refs[0], (A_RGB, A_RGBA, A_RGB6, A_RGB6A8), wh, True)
            _need(a['w'] <= 32767 and a['h'] <= 32767, '%s: affine source too large' % wh)
        elif kind == KIND_GLYPH:
            at = asset(refs[0], (A_ATLAS, A_ATLAS1), wh + ' atlas')
            if refs[1]:
                asset(refs[1], (A_RGB,), wh + ' map')
            if flags & (LF_ROWOFF | LF_COLOFF):
                asset(refs[3], (A_WAVE,), wh + ' wave')
            if aux0 == AUX_LAYOUT:
                lay = asset(refs[2], (A_GLAYOUT,), wh + ' layout')
                gx0 = struct.unpack_from('<Hh', d, lay['data'])[1]
                for k in range(lay['w']):
                    gi, gx = struct.unpack_from('<Hh', d, lay['data'] + 4 * k)
                    _need(gi < at['aux'], '%s: layout glyph %d outside the atlas' % (wh, k))
                    gw = struct.unpack_from('<HBB', d, at['off'] + 16 + 4 * at['aux'] + 4 * gi)[1]
                    _need(gx >= gx0 and gx + gw <= gx0 + lay['aux'], '%s: layout glyph %d outside the text span' % (wh, k))
                    _need(k == 0 or gx >= struct.unpack_from('<Hh', d, lay['data'] + 4 * k - 4)[1],
                          '%s: layout x not non-decreasing' % wh)
            else:
                if aux0 == AUX_STR:
                    asset(refs[2], (A_STR,), wh + ' string')
                else:
                    _need(aux0 < H['n_text'], '%s: text slot' % wh)
                _need(ex >= 6, '%s: glyph cache' % wh)
        elif kind == KIND_TILEMAP:
            _need(TILE_CHECK is not None, '%s: TILEMAP layer but no tile checker (dp_tile, agent S)' % wh)
            asset(refs[0], (A_RGB, A_RGBA), wh + ' sheet', True)
            TILE_CHECK(d, H, cb, ce, v)
        elif kind == KIND_NATIVE:
            _need(aux0 < len(natives), '%s: native index' % wh)
            ss, sp, halo, step, nfl, src = natives[aux0]
            _need(ex >= al16(ss), '%s: native extra too small' % wh)
            if sp:
                _need(cold_off % 16 == 0 and cold_off + sp * bw * bh <= cab, '%s: native scratch outside the cold arena' % wh)
                colds.append((cold_off, cold_off + sp * bw * bh))
            exp_blend = B_COPY if nfl & DEFF2_F_OPAQUE else B_ADD if nfl & DEFF2_F_ADD else B_OVER
            _need(blend == exp_blend, '%s: blend does not match the native flags' % wh)
            if src != SRC_NONE:
                a = asset(refs[1], (A_COV8,) if src == SRC_COVERAGE else (A_RGBA,), wh + ' source')
                _need(a['w'] == bw and a['h'] == bh, '%s: source size != box' % wh)
            direct = (nfl & DEFF2_F_OPAQUE and blend == B_COPY and not mref and params[P_ALPHA] >= 255 and
                      not any(struct.unpack_from(SEG_FMT, d, cb + so + SEG_BYTES * k)[0] == P_ALPHA for k in range(sf, sf + sc)) and
                      not any(struct.unpack_from('<B', d, cb + bo + 24 * k)[0] == P_ALPHA for k in range(bf, bf + bc)))
            if not direct:
                _need(H['band_planes'] >= (3 if nfl & DEFF2_F_OPAQUE else 4), '%s: band too small for the native' % wh)
    extras.sort()
    for a, b in zip(extras, extras[1:]):
        _need(a[1] <= b[0], 'slide %d: layer extras overlap' % si)
    colds.sort()
    for a, b in zip(colds, colds[1:]):
        _need(a[1] <= b[0], 'slide %d: layer cold areas overlap' % si)
    for k in range(nr):
        y0, y1, li, rx0, rx1, _, tv, te = struct.unpack_from(RUN_FMT, d, cb + ro + RUN_BYTES * k)
        _need(y0 < y1 <= Hh and rx0 < rx1 <= W and li < nl and tv < te, 'slide %d run %d' % (si, k))
        # the occluder must be opaque over [rx0, rx1) x [y0, y1) for slide time in [tv, te) (recomputed from the file)
        _need(_occludes(d, H, cb, ce, so, bo, layers[li], y0, y1, rx0, rx1, tv, te),
              'slide %d run %d: layer %d does not occlude' % (si, k, li))


def _occludes(d, H, cb, ce, so, bo, v, r0, r1, c0, c1, tv, te):
    """Python mirror of the builder's proof for one run (the C debug check mirrors it too): no geometry segment is
    active in layer time [wa, wb), so the geometry params hold one value: base before the clock starts, else the end
    value of the last segment started by wa."""
    kind, blend, flags, x0, y0, x1, y1, aux0, aux1 = v[:9]
    refs = v[9:13]
    mref, tst, loop = v[13], v[16], v[17]
    sf, sc, bf, bc = v[19], v[20], v[21], v[22]
    P = list(v[24:36])
    geo = {P_X, P_Y, P_ALPHA, P_VIS}
    if kind == KIND_INDEXED and not flags & LF_WRAP:
        geo.add(K0)
    if kind in (KIND_SPRITE, KIND_COVMAP):
        geo |= {P_SX, P_SY}
    wa = tv - tst
    wb = None if te == T_NEVER else te - tst
    for k in range(sf, sf + sc):
        p, e, sh, rh, t0, t1, v0, v1, rl = struct.unpack_from(SEG_FMT, d, cb + so + SEG_BYTES * k)
        if p not in geo:
            continue
        if loop or ((wb is None or t0 < wb) and t1 > max(wa, 0)):
            return False
        if wa >= 0 and t0 <= wa:
            P[p] = v1  # sorted by (param, t0): the last one started by wa wins
    for k in range(bf, bf + bc):
        if struct.unpack_from('<B', d, cb + bo + 24 * k)[0] in geo:
            return False
    if mref or P[P_VIS] == 0 or P[P_ALPHA] < 255 or blend == B_ADD or c0 < x0 or c1 > x1:
        return False
    def fmt_of(ref):
        o = (ref & ~REF_GLOBAL) if ref & REF_GLOBAL else cb + ref
        return struct.unpack_from('<BBHH', d, o)
    X, Y = P[P_X], P[P_Y]
    if kind == KIND_SPRITE:
        fmt, _, aw, ah = fmt_of(refs[0])
        if fmt not in OPAQUE_FMTS or flags & (LF_ROWOFF | LF_COLOFF):
            return False
        ox, oy = _pclamp(x0 + X - P[P_SX]), y0 + Y - P[P_SY]
        ok = ox <= c0 and ox + aw >= c1 and max(y0, oy) <= r0 and r1 <= min(y1, oy + ah)
    elif kind == KIND_INDEXED:
        if flags & LF_IDX0T:
            return False
        if flags & LF_WRAP:
            ok = y0 <= r0 and r1 <= y1
        else:
            fmt, _, aw, ah = fmt_of(refs[0])
            s = max(1, min(4096, P[K0]))
            ox, oy = _pclamp(x0 + X), _pclamp(y0 + Y)
            ok = ox <= c0 and _pclamp(ox + aw * s) >= c1 and max(y0, oy) <= r0 and r1 <= min(y1, oy + ah * s)
    elif kind == KIND_NOISE:
        ok = y0 <= r0 and r1 <= y1
    elif kind == KIND_AFFINE:
        fmt = fmt_of(refs[0])[0]
        ok = fmt in OPAQUE_FMTS and flags & LF_WRAP and y0 <= r0 and r1 <= y1
    elif kind == KIND_BUFFER:
        fmt, bw, bh = struct.unpack_from('<BxHH', d, H['buffer_dir_off'] + 16 * aux0)
        if fmt == A_IDX8 and flags & LF_IDX0T:
            return False
        ox, oy = _pclamp(x0 + X), y0 + Y
        ok = ox <= c0 and ox + bw >= c1 and max(y0, oy) <= r0 and r1 <= min(y1, oy + bh)
    elif kind == KIND_NATIVE:
        nfl = struct.unpack_from('<B', d, H['native_dir_off'] + 64 * aux0 + 58)[0]
        ok = bool(nfl & DEFF2_F_OPAQUE) and y0 <= r0 and r1 <= y1
    else:
        ok = False
    return bool(ok)


def dump(d):
    H = parse_header(d)
    print('pdp v%d %dx%d size %d crc %08x band_rows %d band_planes %d' % (
        H['version'], H['w'], H['h'], H['file_size'], H['crc32'], H['band_rows'], H['band_planes']))
    print('ram_bytes %d = hot %d (ctx %d + fixed %d + arena %d) + cold %d (buffers %d + arena %d), lead %d ms' % (
        H['ram_bytes'], H['hot_bytes'], CTX_BYTES, H['fixed_bytes'], H['arena_bytes'], H['cold_bytes'], H['cold_fixed'],
        H['cold_arena'], H['lead_ms']))
    print('global_end %d, slides %d, period %d ms, eases %d, text %dx%d B, values %d, buffers %d, natives %d' % (
        H['global_end'], H['n_slides'], H['period_ms'], H['n_ease'], H['n_text'], H['text_bytes'], H['n_values'],
        H['n_buffers'], H['n_natives']))
    if H['scene_tr']:
        print('scene transition: %s' % ('on, %s, %d ms' % scene_tr_read(H)[1:] if scene_tr_read(H)[0] else 'off'))
    pl = plan_read(d)
    if pl:
        print('plan: peak %d B at %d B/s, %d rows (load need free ext flags): %s' % (pl[0], pl[1], len(pl[2]), ' '.join(
            '%d/%d/%d:e%d%s' % (lo, ne, fr, e, 'P' if fl else '') for lo, ne, fr, e, fl in pl[2])))
    if H['n_names']:
        print('names %d: %s' % (H['n_names'], ' '.join('%08x:%s%d' % (hs, 'tv'[k], s) for hs, k, s in names(d))))
    for e in range(H['n_ext']):
        kind, fl, buf, _, size, ident, crc, aux = struct.unpack_from(EXT_FMT, d, H['ext_off'] + 24 * e)
        print('  ext %d %s %s size %d flags %d buffer %d crc %08x aux %#x' % (
            e, {1: 'IMAGE', 2: 'VIDEO', 3: 'STREAM'}.get(kind, '?'), ident.hex(), size, fl, buf, crc, aux))
    for k in range(H['n_natives']):
        name, ver, ss, sp, halo, step, fl, src = struct.unpack_from('<32s16sIHHHBB4x', d, H['native_dir_off'] + 64 * k)
        print('  native %d %s@%s state %d scratch_px %d halo %d step %d flags %d src %d' % (
            k, name.split(b'\0')[0].decode(), ver.split(b'\0')[0].decode(), ss, sp, halo, step, fl, src))
    for i in range(H['n_slides']):
        co, cs, st, dur, ov, ab, fl, cab = struct.unpack_from(SDIR_FMT, d, H['slide_dir_off'] + 32 * i)
        nl, ns, nb, _, lo, so, bo, wo, nw, nr, ro = struct.unpack_from(CHUNK_FMT, d, co)
        print('slide %d: chunk %d+%d start %d dur %d overlap %d arena %d cold %d flags %d layers %d segs %d binds %d '
              'wakes %d runs %d' % (i, co, cs, st, dur, ov, ab, cab, fl, nl, ns, nb, nw, nr))
        for li in range(nl):
            v = struct.unpack_from(LAYER_FMT, d, co + lo + 128 * li)
            print('  L%d %-9s blend %d flags %#x box %d,%d-%d,%d aux %d,%d refs %s mask %#x t %d/%d/%s segs %d+%d '
                  'binds %d+%d extra %d+%d wakes %d+%d frame %d ms p %s' % (
                      li, KIND_NAMES.get(v[0], '?'), v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8],
                      ['%#x' % r for r in v[9:13]], v[13], v[16], v[17], 'never' if v[18] == T_NEVER else v[18], v[19],
                      v[20], v[21], v[22], v[23], v[36], v[37], v[38], v[39], list(v[24:36])))
        for k in range(nr):
            y0, y1, li, rx0, rx1, _, tv, te = struct.unpack_from(RUN_FMT, d, co + ro + RUN_BYTES * k)
            print('  run rows %d..%d cols %d..%d occluder L%d %d..%s ms' % (y0, y1, rx0, rx1, li, tv,
                                                                           'end' if te == T_NEVER else te))


# ------------------------------------------------------------------ CR-14: residency plan of the external images


class PlanError(ValueError):
    pass


def plan_off(d, H):
    """offset of the plan block (after idx[], 4-aligned), or None when the file has no external asset"""
    if not H['n_ext']:
        return None
    so = H['ext_off'] + 24 * H['n_ext']
    n_idx = 0
    if H['n_slides']:
        first, cnt = struct.unpack_from('<HH', d, so + 4 * (H['n_slides'] - 1))
        n_idx = first + cnt
    return al4(so + 4 * H['n_slides'] + 2 * n_idx)


def plan_read(d):
    """(peak_bytes, rate_bps, rows) of the plan stored in d, or None"""
    H = parse_header(d)
    o = plan_off(d, H)
    if o is None or o + 16 > H['global_end'] or struct.unpack_from('<I', d, o)[0] != PLAN_MAGIC:
        return None
    _, n, _, peak, rate = struct.unpack_from(PLAN_HDR_FMT, d, o)
    return peak, rate, [struct.unpack_from(PLAN_ROW_FMT, d, o + 16 + 16 * k) for k in range(n)]


def plan_pack(plan):
    return struct.pack(PLAN_HDR_FMT, PLAN_MAGIC, len(plan['rows']), PLAN_VERSION, plan['peak'], plan['rate']) + b''.join(
        struct.pack(PLAN_ROW_FMT, *r) for r in plan['rows'])


def _circ_union(iv, P):
    """union of [a, b) (0 <= a < P, b > a) on a circle of length P: sorted list, b may pass P; None = the whole circle"""
    iv = sorted(iv)
    out = []
    for a, b in iv:
        if b - a >= P:
            return None
        if out and a <= out[-1][1]:
            out[-1][1] = max(out[-1][1], b)
        else:
            out.append([a, b])
    while len(out) > 1 and out[-1][1] - P >= out[0][0]:  # the last one runs into the first one
        out[-1][1] = max(out[-1][1], out.pop(0)[1] + P)
    if out[-1][1] - out[-1][0] >= P:
        return None
    return [tuple(x) for x in out]


def _plan_schedule(need, dur, P):
    """one reader, every read as late as its deadline (the start of the need) and the reads after it allow, the
    timeline repeating every P: lead (ms before the need starts) of every (asset, interval); PlanError if the reads
    do not fit a period"""
    jobs = sorted(((a + k * P, dur[e], e, j, k) for e, ivs in need.items() for j, (a, _) in enumerate(ivs)
                   for k in range(PLAN_COPIES)), reverse=True)
    t, st = None, {}
    for dl, du, e, j, k in jobs:
        fin = dl if t is None else min(dl, t)
        st[(e, j, k)] = t = fin - du
    lead = {}
    for e, ivs in need.items():
        for j, (a, _) in enumerate(ivs):
            l1, l2 = a + P - st[(e, j, 1)], a + 2 * P - st[(e, j, 2)]
            if l1 != l2:
                raise PlanError('the reads of one period take longer than the period')
            lead[(e, j)] = l1
    return lead


def _plan_peak(wins, pinned, size, P):
    """(peak bytes, time, assets) held or being read at once: windows [load, free) on the circle + pinned"""
    base = sum(size[e] for e in pinned)
    best = (base, 0, sorted(pinned))
    for t, _, _ in wins:
        held = [e for lo, fr, e in wins if (t - lo) % P < (fr - lo) % P or fr - lo >= P]
        tot = base + sum(size[e] for e in held)
        if tot > best[0]:
            best = (tot, t, sorted(set(held) | set(pinned)))
    return best


def plan_compute(d, rate_bps=PLAN_RATE, margin_ms=PLAN_MARGIN_MS, budget=None, fill=False, stored=None,
                 inflate_rate=PLAN_INFLATE_RATE, lmz=1):
    """CR-14: when each external image must be held, from the file alone. The runtime maps a slide's images when the
    slide becomes live and unmaps them when it ends (section 3.6), so an image is needed while a slide whose slice
    lists it is live. One reader reads one file at a time (size / rate + margin); every read ends before its need
    starts and starts as late as possible; an image is held from the start of its read to the end of its need.
    Windows of one image closer than a re-read are joined (mandatory): the minimal plan (default, it leaves the rest of
    the budget to the next ad read during the transition). fill: then, nearest re-use first (Belady), joined while the
    peak stays within budget (fewer reads). An image needed at every time is pinned (held all along).
    stored (ADR-0145 section 2): {16-hex name: bytes on the card} of the pictures kept LMZ1-wrapped; their read is
    stored / rate + size / inflate_rate + margin. Used only when the target reports lmz >= 2 (ADR-0146 section 4: the
    card keeps the wrapped body as received) and the package pushes exactly those files; lmz 1 (default): every
    picture is planned as raw. Bytes held stay the size of the file itself (peak, budget).
    Returns dict(rows, peak, peak_at, peak_assets, rate, reads) or None (no external image); PlanError over budget."""
    H = parse_header(d)
    if not H['n_ext']:
        return None
    n, P = H['n_slides'], H['period_ms']
    ents, slices = _check_ext_table(d, H, H['global_end'], n)
    sd = [struct.unpack_from(SDIR_FMT, d, H['slide_dir_off'] + 32 * i) for i in range(n)]
    size = {e: x[4] for e, x in enumerate(ents) if x[0] == EXT_IMAGE}
    stored = (stored or {}) if lmz >= 2 else {}

    def read_ms(e, s):
        z = stored.get(ents[e][5].hex())
        return -(-s * 1000 // rate_bps) if z is None else -(-z * 1000 // rate_bps) - (-s * 1000 // inflate_rate)
    dur = {e: read_ms(e, s) + margin_ms for e, s in size.items()}
    raw = {}
    for i in range(n):
        for e in slices[i]:
            raw.setdefault(e, []).append((sd[i][2], sd[i][2] + sd[i][3]))
    pinned, need = [], {}
    for e, iv in sorted(raw.items()):
        u = None if n == 1 or P == 0 else _circ_union(iv, P)
        if u is None:
            pinned.append(e)
        else:
            need[e] = u

    def windows(need, dur=dur):
        while True:  # join the windows a re-read would overlap
            lead = _plan_schedule(need, dur, P)
            join = None
            for e, ivs in need.items():
                k = len(ivs)
                for j in range(k):
                    a, _ = ivs[j]
                    pb = ivs[j - 1][1] - (P if j == 0 else 0)  # end of the previous need (circle)
                    if a - lead[(e, j)] < pb:
                        join = (e, j)
                        break
                if join:
                    break
            if not join:
                return lead
            e, j = join
            need[e] = _join(need[e], j, P)
            if need[e] is None:
                del need[e]
                pinned.append(e)

    def peak_of(need, lead):
        wins = [((a - lead[(e, j)]) % P, b % P if b - a < P else b, e) for e, ivs in need.items()
                for j, (a, b) in enumerate(ivs)]
        return _plan_peak(wins, pinned, size, P)

    try:
        lead = windows(need)
    except PlanError:  # one reader cannot keep up within a period: every picture stays (the budget decides)
        pinned += need
        need, lead = {}, {}
    pk = peak_of(need, lead)
    for m, q in PLAN_SLACK if need and not fill else ():  # flux 1.6.1: each read planned m/q times longer (opened earlier)
        n2, p0 = {e: list(v) for e, v in need.items()}, list(pinned)  # while the peak does not grow: slack for a slow read
        try:
            l2 = windows(n2, {e: -(-v * m // q) for e, v in dur.items()})
            p2 = peak_of(n2, l2)
        except PlanError:
            p2 = None
        if p2 and p2[0] <= pk[0]:
            need, lead, pk = n2, l2, p2
            break
        pinned[:] = p0
    if budget is not None and pk[0] > budget:
        raise PlanError('%d B at %d ms (%s) > budget %d B' % (pk[0], pk[1], ', '.join(
            '%s %d B' % (ents[e][5].hex(), size[e]) for e in pk[2]), budget))
    if fill and budget is not None:  # Belady: keep the image re-used soonest across its gap while the peak allows
        failed = set()
        while True:
            gaps = sorted((a - (ivs[j - 1][1] - (P if j == 0 else 0)), e, a, j) for e, ivs in need.items()
                          for j, (a, _) in enumerate(ivs) if (e, a) not in failed)
            for _, e, a, j in gaps:
                trial, pin1 = {k: list(v) for k, v in need.items()}, list(pinned)
                jn = _join(trial[e], j, P)
                if jn is None:
                    del trial[e]
                    pinned.append(e)
                else:
                    trial[e] = jn
                try:
                    tl = windows(trial)
                    tp = peak_of(trial, tl)
                except PlanError:
                    tp = None
                if tp and tp[0] <= budget:
                    need, lead, pk = trial, tl, tp
                    break
                pinned[:] = pin1
                failed.add((e, a))
            else:
                break
    rows = [(0, 0, 0, e, PLAN_PIN) for e in sorted(pinned)]
    rows += sorted(((a - lead[(e, j)]) % P, a % P, b % P, e, 0) for e, ivs in need.items() for j, (a, b) in enumerate(ivs))
    rows.sort(key=lambda r: (r[0], r[3]))
    if not rows:
        return None
    return dict(rows=rows, peak=pk[0], peak_at=pk[1], peak_assets=pk[2], rate=rate_bps,
                reads=sum(len(v) for v in need.values()) + len(pinned))


def _join(ivs, j, P):
    """interval j joined to the one before it (circle): keep the image across the gap; None = the whole circle"""
    ivs = list(ivs)
    if len(ivs) == 1:
        return None
    a0, _ = ivs[j - 1]
    _, b1 = ivs[j]
    if j == 0:  # the last one (previous period) runs into the first one
        b1 += P
    ivs[j - 1] = (a0, b1)
    del ivs[j]
    if b1 - a0 >= P:
        return None
    return sorted(ivs)


def _check_plan(d, H, ge, ents):
    """CR-14 block (mirror of dp_check ck_plan): absent, or a valid table right after idx[]"""
    o = plan_off(d, H)
    if o is None or o + 16 > ge or struct.unpack_from('<I', d, o)[0] != PLAN_MAGIC:
        return None
    _, nr, ver, peak, rate = struct.unpack_from(PLAN_HDR_FMT, d, o)
    _need(ver == PLAN_VERSION and 1 <= nr and o + 16 + 16 * nr <= ge and rate > 0, 'plan header')
    P, prev = H['period_ms'], None
    rows = []
    for k in range(nr):
        lo, ne, fr, e, fl = struct.unpack_from(PLAN_ROW_FMT, d, o + 16 + 16 * k)
        _need(e < len(ents) and ents[e][0] == EXT_IMAGE and fl & ~PLAN_PIN == 0, 'plan row %d: ext / flags' % k)
        if fl & PLAN_PIN:
            _need(lo == ne == fr == 0, 'plan row %d: pinned with times' % k)
        else:
            _need(P > 0 and lo < P and ne < P and fr < P and fr != lo and (ne - lo) % P < (fr - lo) % P,
                  'plan row %d: window' % k)
        _need(prev is None or (lo, e) > prev, 'plan rows not in (load, ext) order')
        prev = (lo, e)
        rows.append((lo, ne, fr, e, fl))
    return peak, rate, rows


# ------------------------------------------------------------------ decks (.pdk): scenes in order with transitions
DECK_MAGIC = 0x4B44504C  # "LPDK"
DECK_VERSION = 1
DECK_CTX_BYTES = 1024
DECK_HDR_FMT = '<IIHHIHHIIIIIIIIIII'
DECK_ENT_FMT = '<IIIHHIIII'
DECK_LOOP = 1
TR_CUT, TR_FADE, TR_LEFT, TR_RIGHT, TR_UP, TR_DOWN, TR_WIPE = range(7)
TR_NAMES = {'cut': TR_CUT, 'fade': TR_FADE, 'left': TR_LEFT, 'right': TR_RIGHT, 'up': TR_UP, 'down': TR_DOWN, 'wipe': TR_WIPE}
TR_MAX_MS = 1 << 22


def deck_planes_bytes(w, h):
    """two private plane sets (3 planes + dirty words each), only when some transition is not a cut"""
    return 2 * (3 * al16(w) * h + al16(4 * ((h + 31) // 32)))


def deck_build(entries, loop=False, lead_ms=0):
    """entries: list of (name, scene bytes, dur_ms, out_kind, out_ms): out_kind / out_ms = transition from this scene
    into the next (like a slide overlap; the last one is ignored unless loop). Returns the deck bytes. RAM: the
    heaviest ADJACENT pair of scenes (hot and cold separately) + the deck context + two plane sets for transitions."""
    n = len(entries)
    assert 1 <= n <= 1024
    hs = [parse_header(e[1]) for e in entries]
    w, h = hs[0]['w'], hs[0]['h']
    ents, start, names = [], 0, bytearray()
    for i, (name, data, dur, kind, out) in enumerate(entries):
        if not loop and i == n - 1:
            kind, out = TR_CUT, 0
        if kind == TR_CUT:
            out = 0
        assert hs[i]['w'] == w and hs[i]['h'] == h, '%s: scene size differs from the deck' % name
        assert dur > out and out <= TR_MAX_MS
        nb = name.encode('utf-8')
        ents.append((start, dur, out, kind, len(nb), len(names), hs[i]['hot_bytes'], hs[i]['cold_bytes'], hs[i]['crc32']))
        names += nb + b'\0'
        start += dur - out
    for i in range(n):
        if n > 1:
            assert ents[i][2] <= ents[(i + 1) % n][1] - ents[(i + 1) % n][2], 'transition %d reaches past the next scene' % i
        else:
            assert 2 * ents[i][2] <= ents[i][1]
    ph = max(e[6] for e in ents)
    pc = max(e[7] for e in ents)
    for i in range(n if loop else n - 1):
        j = (i + 1) % n
        ph, pc = max(ph, ents[i][6] + ents[j][6]), max(pc, ents[i][7] + ents[j][7])
    length = start if loop else ents[-1][0] + ents[-1][1]
    planes = deck_planes_bytes(w, h) if any(e[2] for e in ents) else 0
    eoff = 64
    noff = eoff + 32 * n
    out = bytearray(noff) + names
    while len(out) % 4:
        out.append(0)
    for i, e in enumerate(ents):
        struct.pack_into(DECK_ENT_FMT, out, eoff + 32 * i, *e)
    struct.pack_into(DECK_HDR_FMT, out, 0, DECK_MAGIC, 0, DECK_VERSION, n, len(out), w, h, DECK_LOOP if loop else 0,
                     DECK_CTX_BYTES + ph, planes + pc, lead_ms, eoff, noff, length, planes, ph, pc, 0)
    struct.pack_into('<I', out, 4, zlib.crc32(bytes(out[8:])) & 0xFFFFFFFF)
    return bytes(out)


def deck_check(d):
    """structural validation of a deck (mirror of dp_deck_check); list of errors"""
    errs = []
    try:
        _need(len(d) >= 64, 'deck shorter than its header')
        (magic, crc, ver, n, size, w, h, flags, hot, cold, lead, eoff, noff, length, planes, ph, pc,
         _) = struct.unpack_from(DECK_HDR_FMT, d, 0)
        _need(magic == DECK_MAGIC and ver == DECK_VERSION and size == len(d), 'deck magic/version/size')
        _need(zlib.crc32(d[8:]) & 0xFFFFFFFF == crc, 'deck crc32')
        _need(1 <= n <= 1024 and flags & ~DECK_LOOP == 0 and 1 <= w <= 4096 and 1 <= h <= 4096, 'deck shape')
        _need(eoff % 4 == 0 and eoff >= 64 and eoff + 32 * n <= noff <= len(d), 'deck tables')
        loop = flags & DECK_LOOP
        ents = [struct.unpack_from(DECK_ENT_FMT, d, eoff + 32 * i) for i in range(n)]
        start, xh, xc, anytr = 0, 0, 0, False
        for i, (st, dur, out, kind, nl, no, eh, ec, ecrc) in enumerate(ents):
            nx = ents[(i + 1) % n]
            _need(st == start and dur > out and out <= TR_MAX_MS and kind < 7, 'entry %d timing' % i)
            _need((kind == TR_CUT) == (out == 0), 'entry %d: cut iff no transition time' % i)
            _need(loop or i < n - 1 or out == 0, 'entry %d: last entry of a deck that does not loop has a transition' % i)
            _need(out <= nx[1] - nx[2] if n > 1 else 2 * out <= dur, 'entry %d transition reaches past the next scene' % i)
            _need(nl >= 1 and noff + no + nl < len(d) and d[noff + no + nl] == 0 and 0 not in d[noff + no:noff + no + nl],
                  'entry %d name' % i)
            _need(eh % 16 == 0 and ec % 16 == 0 and eh >= CTX_BYTES, 'entry %d RAM' % i)
            anytr |= out > 0
            start += dur - out
            if loop or i < n - 1:
                xh, xc = max(xh, eh + nx[6]), max(xc, ec + nx[7])
            xh, xc = max(xh, eh), max(xc, ec)
        _need(length == (start if loop else ents[-1][0] + ents[-1][1]), 'deck length')
        _need(ph == xh and pc == xc, 'deck pair RAM %d/%d, expected %d/%d' % (ph, pc, xh, xc))
        pl = deck_planes_bytes(w, h) if anytr else 0
        _need(planes == pl and hot == DECK_CTX_BYTES + ph and cold == pl + pc, 'deck RAM totals')
    except (CheckError, struct.error, IndexError) as e:
        errs.append('fatal: %s' % e)
    return errs


def deck_cli(argv):
    """pdp.py deck OUT.pdk [--loop] [--lead MS] [--intro KIND:MS] SCENE.pdp:DUR[:KIND:MS] ...; --intro: the transition
    into every scene (D65: between two ads, the system's), stored on the entry before it, for entries without KIND"""
    import os
    out, loop, lead, ents, intro = argv[0], False, 0, [], None
    i = 1
    while i < len(argv):
        a = argv[i]
        if a == '--loop':
            loop = True
        elif a == '--lead':
            i += 1
            lead = int(argv[i])
        elif a == '--intro':
            i += 1
            k, ms = argv[i].split(':')
            intro = (TR_NAMES[k], int(ms))
        else:
            parts = a.split(':')
            path, dur = parts[0], int(parts[1])
            kind, ms = (TR_NAMES[parts[2]], int(parts[3])) if len(parts) >= 4 else intro or (TR_CUT, 0)
            data = open(path, 'rb').read()
            errs = check(data)
            if errs:
                raise SystemExit('%s: %s' % (path, errs))
            ents.append((os.path.relpath(path, os.path.dirname(os.path.abspath(out)) or '.'), data, dur, kind, ms))
        i += 1
    d = deck_build(ents, loop, lead)
    open(out, 'wb').write(d)
    H = struct.unpack_from(DECK_HDR_FMT, d, 0)
    print('%s: %d scenes, hot %d + cold %d bytes (heaviest adjacent pair %d + %d, transition planes %d); sum over scenes '
          'would be %d + %d' % (out, len(ents), H[8], H[9], H[15], H[16], H[14], sum(parse_header(e[1])['hot_bytes'] for e in ents),
                                sum(parse_header(e[1])['cold_bytes'] for e in ents)))
    return 0


def unz(d):
    """the file itself when d is LMZ1(file) (ADR-0145 section 2; the format: v2/compiler/lmz.py), else d"""
    if d[:4] != LMZ_MAGIC:
        return d
    n, m = struct.unpack_from('<IB', d, 4)
    z = zlib.decompressobj(-15)
    f = z.decompress(d[16:], n + 1)
    if m != 1 or len(f) != n or not z.eof or z.unused_data:
        raise ValueError('LMZ1 container: method %d, %d bytes of %d' % (m, len(f), n))
    return f


def plan_cli(argv):
    """pdp.py plan FILE.pdp [--rate B/S] [--margin MS] [--budget BYTES] [--fill] [--z DIR] [--lmz N] [--inflate-rate B/S]:
    the residency plan the file would get (--z: with the pictures as stored in DIR, wrapped or not; they count as wrapped
    only with --lmz 2, the target's GET /rt2 "lmz")"""
    import os
    d = unz(open(argv[0], 'rb').read())
    kw = dict(fill='--fill' in argv)
    rest = [a for a in argv[1:] if a != '--fill']
    for i in range(0, len(rest) - 1, 2):
        if rest[i] == '--z':
            kw['stored'] = {f[:16]: os.path.getsize(os.path.join(rest[i + 1], f)) for f in sorted(os.listdir(rest[i + 1]))
                            if f.endswith('.lma') and open(os.path.join(rest[i + 1], f), 'rb').read(4) == LMZ_MAGIC}
            continue
        kw[{'--rate': 'rate_bps', '--margin': 'margin_ms', '--budget': 'budget',
            '--inflate-rate': 'inflate_rate', '--lmz': 'lmz'}[rest[i]]] = int(rest[i + 1])
    p = plan_compute(d, **kw)
    if not p:
        print('%s: no external image' % argv[0])
        return 0
    print('%s: %d rows, %d reads per period, peak %d B at %d ms (%d images), %d pinned' % (
        argv[0], len(p['rows']), p['reads'], p['peak'], p['peak_at'], len(p['peak_assets']),
        sum(1 for r in p['rows'] if r[4])))
    for lo, ne, fr, e, fl in p['rows']:
        print('  ext %3d %s' % (e, 'pinned' if fl else 'load %d need %d free %d' % (lo, ne, fr)))
    return 0


def main(argv):
    if len(argv) < 3 or argv[1] not in ('check', 'dump', 'deck', 'plan'):
        print(__doc__)
        return 2
    if argv[1] == 'deck':
        return deck_cli(argv[2:])
    if argv[1] == 'plan':
        return plan_cli(argv[2:])
    d = unz(open(argv[2], 'rb').read())
    if d[:4] == struct.pack('<I', DECK_MAGIC):
        errs = deck_check(d)
        for e in errs:
            print('%s: %s' % (argv[2], e))
        print('%s: %s' % (argv[2], 'ok' if not errs else 'invalid'))
        return 1 if errs else 0
    if argv[1] == 'dump':
        dump(d)
        return 0
    errs = check_lma(d) if d[:4] == LMA_MAGIC else check(d)
    for e in errs:
        print('%s: %s' % (argv[2], e))
    if not errs:
        print('%s: ok' % argv[2])
    return 1 if errs else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
