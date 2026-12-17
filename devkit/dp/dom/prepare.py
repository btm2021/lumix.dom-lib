#!/usr/bin/env python3
"""prepare.py: .dom (subset) <-> .pdom, the transfer form of a scene. Format: docs/05_pdom_de_xuat.md (2.0);
--pdom 3 writes the part of docs/10_pdom_3.md implemented so far (PROGRAM 2.0 sequence, step phases, no Studio tail).

    python3 prepare.py in.dom out.pdom              # scene + the original text (SOURCE section, deflate)
    python3 prepare.py in.dom out.pdom --no-source  # scene only
    python3 prepare.py in.dom patch.pdom --only ID  # patch: element ID only (for rtl_replace)
    python3 prepare.py in.dom --list                # uid table: uid kind x y w h id
    python3 prepare.py in.dom --assign-ids          # every element without id gets one, written back into in.dom
    python3 prepare.py --unpack in.pdom out.dom     # .pdom -> .dom: the original bytes, or regenerated from records
    python3 prepare.py in.dom out.pdom --size 128x32           # lay out for another panel than <meta hardware>
    python3 prepare.py in.dom --check-sizes 64x32,128x32,192x64  # per size: ok / what overflows (element id)
    python3 prepare.py in.dom out.pdom --pdom 3     # .pdom 3.0 from a DOM Script 2 file (four blocks)
    python3 prepare.py in.dom out.pdom --pdom 3 --measure runtime/build/pdom_info   # REQ.ram_bytes measured
    python3 prepare.py in.dom --deps [--packages DIR] [--deff-catalog FILE]   # JSON: packages and effects needed
    python3 prepare.py in.dom --lock [--packages DIR] [--deff-catalog FILE]   # write packages: of <description>
    python3 prepare.py in.dom out.pdom --pdom 3 --json-errors   # errors as one JSON line on stderr
    python3 prepare.py in.dom out.pdom --pdom 3 --deff-catalog FILE   # the native effect catalog (default below)
    python3 prepare.py in.dom out.pdom --max-size N   # size limit of the whole .pdom in bytes (default 49152)

Exit codes: 0 ok; 1 refused (line/id; also a pin that differs from the package / catalog entry); 2 usage or I/O;
3 something needed is not there: a package not installed (or not at the wanted version), or an effect pinned in
<description> packages: that the catalog does not have (also --lock: an effect the catalog does not have at all).

--json-errors (stderr, one line):
    {"error": "missing-package", "packages": [{"name", "version" (or null), "type": "package" | "deff"}]}   exit 3
    {"error": "package-hash", "packages": [{"name", "version", "pinned", "sha256", "type": "package" | "deff"}]}
    {"error": "dom", "message": "dòng N …"}                                                                  exit 1
--deps (stdout): a JSON list, packages first (discovery order), then effects (order written):
    {"type": "package", "name", "version" (wanted or null), "found", "installed" (version or null), "sha256" (of the
     installed copy), "pinned" (sha256 of the pin or null), "via", "dir"}
    {"type": "deff", "name": "effect/snow", "version" (written, else the pin's, else null), "found" (in the catalog),
     "installed" (the catalog version a bake / --lock takes: the wanted one, else the newest), "sha256" (its
     content_id), "pinned" (the pin's sha256 when it pins that version), "via" ("<deff> dòng N", "effect: dòng N"),
     "dir" (the catalog file)}

Native effects (.pdom 3, docs/11): <deff src="kind/name@X.Y.Z" [id] [layer=under|over] [seed=N] [hidden]
[input="asset:a[, asset:b]"] [style="opacity: …; mask: url(asset:m)"]>, and the CSS shorthands effect (over),
fx-background (under), fx-border (over) of css.py (a bare name gets the prefix effect/, background/, border/; no
argument but `seed N`). Checked against the catalog (find_catalog), pinned in <description> packages: (sha256 =
the catalog's content_id). Written as:
  element record, kind 11 (K_DEFF), 60 bytes as every element; for kind 11 the fields mean (byte offset):
     8 kind = 11; 9 flags bit 0 hidden; 10 alpha; 12..19 x y w h = the instance box (default: the parent's box:
     element, or the whole panel for a program / the scene); 20 z; 4 parent = the element it belongs to (0 outside
     every program); 26 asset u16 = the effect (asset kind 3, name "kind/name@version", w = h = 0);
     28 color u32 = seed (seed=, else the element's uid); 32 toff u32 = input 0 asset index (bits 0..15) | input 1
     asset index (bits 16..31), 0xFFFF = none; 38 cap u16 = mask asset index, 0xFFFF = none; 56 param u32 = the
     instance's layer in bits 0..7 (1 under, 2 over, 3 filter), other bits 0; font, sx, sy, tlen, boff, blen, the
     u16 at 50 = 0; no animation steps.
  inputs and mask: ordinary asset records sized to the instance box, name as written ("asset:tên"): an RGB input is
     asset kind 0 (w * h * 3 bytes, planes R, G, B, like an image); a MASK8 input and a mask are asset kind 4
     (A_MASK8, w * h bytes). The compiler writes the reference; the asset baker (Studio / server, as for images)
     makes the bytes at that size. MASK8 bytes = the image's alpha when it has an alpha channel, else its luma
     (77 R + 150 G + 29 B) >> 8.
  section DEFFS (id 9, ver 1.0), right after REQ: count u16, rec_size u16 = 44, then one record (44 B) per distinct
     effect sorted by name_hash: name_hash u32 (FNV-1a 32 of "kind/name@version"), content_id 32 B, state_size
     u32 (the largest of any build, see load_catalog), layer u8 (the catalog's default), flags u8 (deff_flags: 1 OPAQUE, 2 ADD), state_per_px u16 at offset 42.
  REQ.ram_bytes = the loader's measure with --measure runtime/build/pdom_info (effects included); without it the
     effects' share alone (deff_ram, equal to what the loader adds for them): per instance, n = w * h,
     AL16(368 + AL16(n) * P + AL16(state_per_px * n) + AL16(state_size)) + 16, AL16 = up to a multiple of 16,
     P = 3 (OPAQUE without a mask) or 4, + 4 for a filter's source. Inputs and the mask are assets, not counted.

Stands in for Studio: checks the script, lays it out (boxes, z order, text alignment, animation numbers) and
writes records the board only has to check and copy. Rule: every construct of the subset has a .pdom
representation; anything else is refused with its line and element id, never dropped. Standard library only.
"""
import importlib.util
import math
import os
import re
import struct
import unicodedata
import sys
import zlib
from fractions import Fraction
from html import escape

MAGIC, VER_MAJOR, VER_MINOR = b"PDOM", 2, 0
PDOM_MAX = 48 * 1024  # bytes of a whole .pdom a card takes: firmware LMX_RT2_PDOM_MAX = runtime RTL_PDOM_MAX
HDR, EREC, AREC, SREC = 40, 60, 24, 12
HFMT = "<4sBBHHHIHHHHHHIII"
EFMT = "<IIBBBBhhHHhhhHIIHHIBBHHHII"
EF = "uid parent kind flags alpha font x y w h z sx sy asset color toff tlen cap boff blen idlen na a0 style idoff param".split()
AFMT = "<BBBBiiIII"
AF = "prop flags reps role a b delay dur period".split()
K_RECT, K_TEXT, K_IMAGE, K_VIDEO, K_GROUP, K_PROGRAM, K_BORDER, K_CANVAS = range(1, 9)
K_DEFF = 11  # .pdom 3: a native effect instance (docs/11 section 4); 9 sprite, 10 tilemap are docs/10's
A_DEFF = 3  # asset kind of a native effect: name = "kind/name@version", w = h = 0 (bytes: the card's SD library)
A_MASK8 = 4  # asset kind of an 8-bit plane, w * h bytes (an effect's MASK8 input, a <deff> mask); RGB inputs are kind 0
P_X, P_Y, P_SRC_X, P_SRC_Y, P_ALPHA, P_COLOR, P_FX_T, P_SCALE = 0, 1, 5, 6, 7, 8, 15, 32  # 0..15 = rt.h props;
# P_SCALE is the format's own number (no runtime property yet: the board skips it). P_FX_T steps carry the RT_FX
# kind in role bits 3..7 (FX below; role & 7 = in/out).
A_EASE, A_REPEAT, A_TRACK = 1, 2, 8
# .pdom 3 step flags (docs/10 section 3): phase in bits 4..5, bit 6 relative; role bits 0..2 stay 0
PH_LOOP, PH_ENTER, PH_EXIT, PH_ONCE, A_REL = 0, 1 << 4, 2 << 4, 3 << 4, 64
A_TOKEN = 128  # 3.x colour track step: an end with bit 31 is THEMES token (low byte)
NEXT_AUTO, NEXT_STAY = 0, 0xFFFFFFFF
THEME_TOKENS = ("--bg", "--bg-alt", "--ink", "--ink-soft", "--accent", "--offer", "--line")  # THEMES 1.1, tokens 0..6
SCRIPT_PROPS = ("x", "y", "w", "h", "z", "src_x", "src_y", "alpha", "color", "clip_x", "clip_y", "clip_w", "clip_h",
                "visible")  # rt_prop_t 0..13 = script.py PROPS
GLOBAL = "__scene__"  # DOM 2: pseudo-program holding elements outside every <program> (no record, parent 0)
PHASES = {"loop": PH_LOOP, "enter": PH_ENTER, "exit": PH_EXIT, "once": PH_ONCE}
TRACK_PROPS = {"x": 0, "y": 1, "src_x": 5, "src_y": 6, "alpha": 7, "color": 8, "clip_x": 9, "clip_y": 10, "clip_w": 11,
               "clip_h": 12}  # rt.h rt_prop_t
R_IN, R_OUT, R_SCROLL, R_KEYS = 1, 2, 3, 4
S_PROGRAM, S_EVENTS, S_SCRIPT, S_HEAD, S_SOURCE = 1, 2, 3, 4, 16
S_PARAMS, S_THEMES, S_NAMES, S_REQ, S_DEFFS = 5, 6, 7, 8, 9  # .pdom 3 (docs/10 sections 5-7, docs/11 section 4)
RT_MIN = 0x0300  # REQ.rt_min: runtime that reads .pdom 3.0
PT = {"int": 1, "fix": 2, "bool": 3, "color": 4, "time": 5, "str": 6, "asset": 7, "enum": 8, "map": 9}
ROLE_IDX = {None: 0, "owner": 1, "manager": 2, "staff": 3}  # PARAMS flags bits 2..3 = script.py's decl records
RT_COLOR_P, RT_ALPHA_P, RT_VISIBLE_P, PROP_INV = 8, 7, 13, 0x80
V1 = 0x0100  # section version 1.0 (major << 8 | minor)
V2 = 0x0200  # PROGRAM 2.0 of .pdom 3
PREC3 = 24   # PROGRAM 2.0 record: uid, dur, next, when_off, when_len, exit_ms, flags (bit 0 first), reserved
FONT_W, FONT_H, MAX_CAP, BIND_CAP, MAX_ANIMS = 6, 8, 255, 32, 64
SPEED_MMPS = (20, 26, 35, 45, 60, 78, 103, 135, 178, 233, 307, 403, 529, 695, 913, 1200)  # lumix_dom fx_trans.c
VOID = {"meta", "img", "br", "hr", "source", "input", "param", "effect", "border", "key", "qr", "deff"}
TEXT_TAGS = ("p", "h1", "h2", "h3", "span", "div")
CONTENT = TEXT_TAGS + ("marquee", "img", "video", "canvas", "qr", "stream")
K_STREAM = 12  # ADR-0141: a box showing the card's rt_canvas (LRT2 `fr`); .pdp only, .pdom has no such kind
FITS = ("none", "cover", "contain", "fill")  # ADR-0109 fit of <img> / <video> / <stream>, index = the value written
MAX_BUFFERS = 8  # ADR-0141 section 1: canvas + video + stream buffers of one scene
NEED_ID = ("program", "area", "border") + CONTENT
EVENTS = ("enter", "leave", "pause", "resume", "cue", "change", "load", "error", "scan", "near", "far", "dwell",
          "door", "key", "offline", "online", "tap", "input", "submit", "message")  # kind = index + 1, 0 = emit name
BORDERS = ("solid", "dashed", "dotted", "double", "run", "chase", "rainbow", "blink", "glow", "gradient", "pattern")
MOVES = ("fade", "move-left", "move-right", "move-up", "move-down")  # played as ALPHA / SRC_X / SRC_Y steps
FX = ("none", "fade", "slide-left", "slide-right", "slide-up", "slide-down", "wipe-left", "wipe-right", "wipe-up",
      "wipe-down", "curtain", "blinds", "dissolve")  # RT_FX_* of rt.h; names past MOVES play as RT_FX_T steps
EFFECTS = MOVES + FX[2:]
FONTS = ("5x7", "pixel8", "pixel16")  # record font 0..2: built-in 5x7, Lumix Pixel 8, Lumix Pixel 16
ALIGN = {"left": 0, "start": 0, "center": 1, "right": 2, "end": 2}
VALIGN = {"top": 0, "middle": 4, "bottom": 8}
VALIGN_MIDDLE, RT_WRAP, VALIGN_MASK = 4, 16, 12
OVERFLOW = ("clip", "ellipsis", "scroll", "shrink")  # RT_OVER_* of rt.h
HW = ("hardware", "board", "panel", "cols", "rows", "layout", "width", "height", "color", "depth", "pitch", "target",
      "touch", "env")
NAMES = {"black": 0x000000, "white": 0xFFFFFF, "red": 0xFF0000, "green": 0x008000, "blue": 0x0000FF,
         "yellow": 0xFFFF00, "gold": 0xFFD700, "orange": 0xFFA500, "gray": 0x808080, "grey": 0x808080}
DAY = r"(mon|tue|wed|thu|fri|sat|sun)"
WHEN = re.compile(r"(time \d\d:\d\d-\d\d:\d\d|date \d{4}-\d\d-\d\d\.\.\d{4}-\d\d-\d\d|"
                  rf"weekday {DAY}(-{DAY})?(,{DAY}(-{DAY})?)*|:[a-z][a-z0-9-]*)")
FRAME = re.compile(r"([^{}]+)\{([^{}]*)\}")


def sibling(name, modname):
    """Loads dom/<name> next to this file (also under python3 -I, which does not put this directory on sys.path)."""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    if not os.path.exists(path):
        return None
    if modname not in sys.modules:
        spec = importlib.util.spec_from_file_location(modname, path)
        mod = importlib.util.module_from_spec(spec)
        sys.dont_write_bytecode = True
        sys.modules[modname] = mod
        spec.loader.exec_module(mod)
    return sys.modules[modname]


CSS = sibling("css.py", "lmx_css")  # the CSS layer: <style>, class, utilities, layout (docs/08)
QR = sibling("qr.py", "lmx_qr")  # static <qr>: matrix and merged rects at prepare time (docs/08 section 6)
HTMLParser = sibling("htmlparser.py", "lmx_htmlparser").HTMLParser  # CPython 3.12.11 html.parser, vendored
DomError = CSS.DomError


# ------------------------------------------------------------------ parsing

class Node:
    def __init__(self, tag, attrs, line, off):
        self.tag, self.attrs, self.line, self.off = tag, attrs, line, off
        self.kids, self.text, self.inner, self.inner_end = [], "", 0, 0


class Parser(HTMLParser):
    def __init__(self, src):
        super().__init__(convert_charrefs=True)
        self.root = Node("#root", {}, 0, 0)
        self.stack = [self.root]
        self.starts = [0] + [m.end() for m in re.finditer("\n", src)]

    def _pos(self):
        line, col = self.getpos()
        return self.starts[line - 1] + col

    def _node(self, tag, attrs):
        n = Node(tag, {k: (v if v is not None else "") for k, v in attrs}, self.getpos()[0], self._pos())
        n.inner = n.off + len(self.get_starttag_text())
        self.stack[-1].kids.append(n)
        return n

    def handle_starttag(self, tag, attrs):
        n = self._node(tag, attrs)
        if tag not in VOID:
            self.stack.append(n)

    def handle_startendtag(self, tag, attrs):
        self._node(tag, attrs)

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if self.stack[-1].tag != tag:
            raise DomError(f"dòng {self.getpos()[0]}: </{tag}> không khớp {where(self.stack[-1])}")
        self.stack.pop().inner_end = self._pos()

    def handle_data(self, data):
        self.stack[-1].text += data


def parse(src):
    p = Parser(src)
    p.feed(src)
    p.close()
    if len(p.stack) != 1:
        raise DomError(f"{where(p.stack[-1])} chưa đóng")
    return p.root


def walk(n):
    for k in n.kids:
        yield k
        yield from walk(k)


def where(n):
    i = n.attrs.get("id")
    return f"dòng {n.line} <{n.tag}" + (f' id="{i}"' if i else "") + ">"


def allow(n, names, ev=False, bind=False):
    for k in n.attrs:
        if k not in names and not (ev and k.startswith("on") and len(k) > 2) and not (bind and k.startswith("bind-")):
            raise DomError(f"{where(n)}: thuộc tính '{k}' chưa có trong tập con")


def kids(n, tags):
    if n.text.strip():
        raise DomError(f"{where(n)}: chữ '{n.text.strip()[:24]}' phải nằm trong thẻ con")
    for k in n.kids:
        if k.tag not in tags:
            raise DomError(f"{where(k)}: tập con không có <{k.tag}> trong <{n.tag}>")
    return n.kids


def style(n, names):
    out = {}
    for decl in n.attrs.get("style", "").split(";"):
        if not decl.strip():
            continue
        if ":" not in decl:
            raise DomError(f"{where(n)}: style '{decl.strip()}' sai")
        k, v = decl.split(":", 1)
        k = k.strip().lower()
        if k not in names:
            raise DomError(f"{where(n)}: CSS '{k}' chưa có trong tập con (ở đây: {', '.join(names)})")
        out[k] = v.strip()
    return out


# ------------------------------------------------------------------ values

def color(v, w):
    v = v.strip().lower()
    if v in NAMES:
        return NAMES[v]
    if re.fullmatch(r"#[0-9a-f]{3}|#[0-9a-f]{6}", v):
        return int(v[1:] if len(v) == 7 else "".join(c * 2 for c in v[1:]), 16)
    raise DomError(f"{w}: màu '{v}' chưa hỗ trợ (dùng #rgb, #rrggbb hoặc tên cơ bản)")


def ms(v, w):
    v = v.strip()
    try:
        r = int(float(v[:-2])) if v.endswith("ms") else int(float(v[:-1]) * 1000) if v.endswith("s") else int(v)
    except ValueError:
        raise DomError(f"{w}: thời gian '{v}' sai") from None
    if not 0 <= r <= 0x7FFFFFFF:
        raise DomError(f"{w}: thời gian '{v}' ngoài 0..2^31-1 ms")
    return r


def intval(v, w, lo, hi, what):
    try:
        r = int(v)
    except ValueError:
        raise DomError(f"{w}: {what} '{v}' sai") from None
    if not lo <= r <= hi:
        raise DomError(f"{w}: {what} {r} ngoài {lo}..{hi}")
    return r


def num(v, mod, w):
    v = v.strip()
    try:
        if v.endswith("mod"):
            return int(float(v[:-3]) * mod)  # language rule: odd pixels round down
        return int(v[:-2] if v.endswith("px") else v)
    except ValueError:
        raise DomError(f"{w}: số '{v}' sai") from None


def opacity(v, w):
    try:
        return max(0, min(255, round(float(v) * 255)))
    except ValueError:
        raise DomError(f"{w}: opacity '{v}' sai") from None


def fnv(b):
    h = 2166136261
    for c in b:
        h = ((h ^ c) * 16777619) & 0xFFFFFFFF
    return h or 1


def pitch_dmm(v, w):
    v = v.strip().lower()
    try:
        p = round(float(v[:-2] if v.endswith("mm") else v) * 10) if v else 50
    except ValueError:
        raise DomError(f"{w}: pitch '{v}' sai") from None
    if not 1 <= p <= 65535:
        raise DomError(f"{w}: pitch '{v}' ngoài tầm")
    return p


def scroll_ms(dist, speed, pitch):
    """One marquee pass: speed 1..16 -> mm/s (table of the old runtime) -> px/s x16 at this pitch, rounded up."""
    q4 = min((SPEED_MMPS[speed - 1] * 160 + pitch // 2) // pitch, 65535)
    return (dist * 16000 + q4 - 1) // q4


def phases(speed, tin, tout, dur):
    """Item timing of the old runtime: in/out take 3000/speed ms each, clamped into the item's duration."""
    tr = 3000 // speed
    i = min(tr if tin in EFFECTS else 0, dur)
    return i, min(tr if tout in EFFECTS else 0, dur - i)


def script_module():
    """Agent C's dom/script.py: encode(text, elements) -> bytes, decode(bytes) -> text, split(bytes) -> (S, E),
    reverse(S, E) -> (sources, bindings), VERSION (u16), ScriptError. None if absent."""
    script = sibling("script.py", "lmx_script")
    if script is None:
        return None
    need = ("encode", "decode", "split", "reverse", "VERSION", "ScriptError")
    return script if all(hasattr(script, a) for a in need) else None


# ------------------------------------------------------------------ .dom -> scene

class Scene:
    def __init__(self):
        self.W = self.H = 0
        self.pitch = 50
        self.els, self.progs, self.events, self.scripts, self.head = [], [], [], [], b""
        self.buffers = {}  # canvas id -> dp buffers its script needs (draw into one, tiles() maps)
        self.ttf = {}  # font record id 3.. -> the v2 compiler's TtfFont of an @font-face at one font-size


def kf_block(name, body, line):
    """One @keyframes body -> [(per mille, {prop: value})] (css.py calls this for every @keyframes)."""
    frames = []
    w = f"dòng {line} <style>"
    for f in FRAME.finditer(body):
        decls = {}
        for d in f.group(2).split(";"):
            if d.strip():
                k, _, v = d.partition(":")
                decls[k.strip().lower()] = v.strip()
        for sel in f.group(1).split(","):
            sel = sel.strip().lower()
            pm = 0 if sel == "from" else 1000 if sel == "to" else None
            if sel.endswith("%"):
                try:
                    pm = round(float(sel[:-1]) * 10)
                except ValueError:
                    pass
            if pm is None or not 0 <= pm <= 1000:
                raise DomError(f"{w}: @keyframes {name}: '{sel}' sai")
            frames.append((pm, decls))
    if FRAME.sub("", body).strip():
        raise DomError(f"{w}: @keyframes {name}: '{FRAME.sub('', body).strip()[:30]}' sai")
    return frames


def key_value(k, v, e, w):
    """One keyframe declaration -> [(prop, absolute value)]. left/top/translate move from the laid-out box."""
    def px(s):
        m = re.fullmatch(r"(-?\d+)(px)?", s.strip())
        if not m:
            raise DomError(f"{w}: @keyframes: '{s}' cần số px")
        return int(m.group(1))

    if k == "opacity":
        return [(P_ALPHA, opacity(v, w))]
    if k == "color":
        return [(P_COLOR, color(v, w))]
    if k in ("left", "top"):
        return [(P_X, e["x"] + px(v))] if k == "left" else [(P_Y, e["y"] + px(v))]
    m = re.fullmatch(r"(translate|translatex|translatey|scale)\(([^()]*)\)", v.strip().lower()) if k == "transform" else None
    if m:
        args = [x for x in m.group(2).split(",") if x.strip()]
        if m.group(1) == "scale" and len(args) == 1:
            try:
                return [(P_SCALE, round(float(args[0]) * 256))]
            except ValueError:
                pass
        if m.group(1) == "translatex" and len(args) == 1:
            return [(P_X, e["x"] + px(args[0]))]
        if m.group(1) == "translatey" and len(args) == 1:
            return [(P_Y, e["y"] + px(args[0]))]
        if m.group(1) == "translate" and len(args) in (1, 2):
            return [(P_X, e["x"] + px(args[0]))] + ([(P_Y, e["y"] + px(args[1]))] if len(args) == 2 else [])
    raise DomError(f"{w}: @keyframes: '{k}: {v}' chưa có (opacity, color, left, top, translate, scale)")


def mix_at(prop, a, b, q, dur, ease):
    """A step's value q ms into its dur ms, in the board's integer math (rt.c ease, lerp, mix_val)."""
    p = (q << 15) // dur
    if ease:
        p = ((p * p) >> 15) * (98304 - 2 * p) >> 15

    def lerp(x, y):
        d = (y - x) * p
        return x + (d // 32768 if d >= 0 else -(-d // 32768))
    if prop != P_COLOR:
        return lerp(a, b)
    return sum(lerp(a >> s & 255, b >> s & 255) << s for s in (16, 8, 0))


def retime(sc, spans):
    """Several programs play in turn, but the board runs every track on one clock from load (rt.c anim_apply).
    Each element's tracks move to its program's start O = sum of dur x max(repeat, 1) before it (docs/08 section 5):
    in/out and keyframe loops play from every start of the program (unroll), cut at its end, and repeat every show T.
    An endless loop whose cycle divides T keeps its cycle, turned so it starts at O; so do all endless loops of an
    element that would pass MAX_ANIMS steps unrolled (they then drift from show to show). Marquee scrolls stay on the
    scene clock. Runs before an area's moving loop is copied onto what is inside it (layout)."""
    T = sum(p["dur"] * max(p["repeat"], 1) for p in sc.progs)
    o = 0
    for p, (first, end) in zip(sc.progs, spans):
        d, r = p["dur"], max(p["repeat"], 1)
        for e in sc.els[first:end]:
            tracks = {}
            for an in e["anims"]:
                tracks.setdefault(an[0], []).append(an)  # one track per property
            runs = []  # (steps, how to turn it if it is an endless loop)
            for prop, steps in tracks.items():
                reps, role = steps[0][2], steps[0][3] & 7
                cyc = max(steps[0][8], max(s[6] + s[7] for s in steps))  # rt.c: cycle = max(period, last end)
                lp = (steps, o % cyc, cyc) if role == R_KEYS and not reps else None
                if role == R_SCROLL:
                    runs.append((steps, None))
                elif lp and T % cyc == 0:
                    runs.append((turn(*lp), lp))
                else:
                    runs.append((unroll(steps, cyc, o, d, r, T, {P_X: e["x"], P_Y: e["y"], P_ALPHA: e["alpha"],
                                                                 P_COLOR: e["color"]}.get(prop, steps[0][4])), lp))
            if sum(len(x) for x, _ in runs) > MAX_ANIMS:  # endless loops keep their cycle then (drift between shows)
                runs = [(turn(*lp) if lp else x, lp) for x, lp in runs]
            e["anims"] = [a for x, _ in runs for a in x]
            if len(e["anims"]) > MAX_ANIMS:
                raise DomError(f"dòng {e['line']} id '{e['id']}': quá {MAX_ANIMS} bước hoạt ảnh (program {d} ms × {r} "
                               "lần, vào/ra chạy lại mỗi chu kỳ trong đó: kéo dài cycle-/dur, bớt repeat)")
        o += d * r


def unroll(steps, cyc, o, d, r, T, rest):
    """One track played as the board plays it from load (rt.c anim_apply: q = el % cyc, the first step's `from`
    before it, after `reps` cycles the element's own value `rest`), from each start o + k*d of its program, cut at
    the program's end: steps of one show (period T). A step over the end stops there, linearly (ponytail: an eased
    step loses its curve in that last piece)."""
    s0, out, last = steps[0], [], None
    reps, n = s0[2], -(-d // cyc)  # cycles that start inside the program
    for k in range(r):
        base = o + k * d
        for j in range(min(reps or n, n)):
            if s0[6] and last not in (None, s0[4]):  # a gap before the first step: it holds that step's `from`
                out.append(s0[:2] + (0, s0[3], s0[4], s0[4], base + j * cyc, 0, T))
            for prop, fl, _, role, a, b, t, du, _ in steps:
                t += j * cyc
                if t < d:
                    cut = min(du, d - t)
                    if cut < du:
                        b, fl = mix_at(prop, a, b, cut, du, fl & A_EASE), fl & ~A_EASE
                    out.append((prop, fl, 0, role, a, b, base + t, cut, T))
                    last = b
        if reps and reps * cyc < d and last != rest:  # a loop of n cycles ends at the element's own value
            out.append(s0[:2] + (0, s0[3], rest, rest, base + reps * cyc, 0, T))
            last = rest
    return out


def turn(steps, s, cyc):
    """An endless keyframe track (one property) turned by s ms inside its cycle: what played at 0 plays at s."""
    if not s:
        return steps
    out = []
    for st in steps:
        prop, fl, _, role, a, b, t, du, _ = st
        t += s
        if t >= cyc:
            out.append((prop, fl, 0, role, a, b, t - cyc, du, cyc))
        elif t + du <= cyc:
            out.append((prop, fl, 0, role, a, b, t, du, cyc))
        else:  # runs over the cycle's end: two linear halves meeting at the exact value
            v, cut = mix_at(prop, a, b, cyc - t, du, fl & A_EASE), cyc - t
            out += [(prop, fl & ~A_EASE, 0, role, a, v, t, cut, cyc), (prop, fl & ~A_EASE, 0, role, v, b, 0, du - cut, cyc)]
    if steps[0][6] and steps[0][4] != steps[-1][5]:  # the hold before the first step starts at s now
        out.append((steps[0][0], steps[0][1], 0, steps[0][3], steps[0][4], steps[0][4], s, 0, cyc))
    return sorted(out, key=lambda x: x[6])


# Lumix Pixel advances (runtime/src/rt_font_vi.c): 6 px but these; Lumix Pixel 16 is the same at 2x; 5x7 is 6 px.
ADV8 = dict({" ": 5, "°": 4, "·": 3, "‘": 3, "’": 3, "•": 4, "—": 8},
            **{c: 7 for c in "ĐđƠơƯưẤấẦầẨẩẪẫẮắẰằẲẳẴẵẾếỀềỂểỄễỐốỒồỔổỖỗỚớỜờỞởỠỡỢợỨứỪừỬửỮữỰự"})
LINE_H = (8, 13, 26)  # line cell of font 0, 1, 2


def text_px(text, font):
    """Width of one line in pixels, as the runtime lays it out (rt_text_width)."""
    if not font:
        return len(text) * FONT_W
    return sum(ADV8.get(c, 6) for c in unicodedata.normalize("NFC", text)) * font


def layout(src, size=None, warn=None, pdom=2, info=None, base_dir=None, packages=None):
    """.dom -> Scene for the panel of its <meta hardware> or `size` = (w, h). warn: list that gets (id, text) for
    what does not fit (layout overflow, cut text). pdom 3: programs as a sequence (next, dur optional), steps carry a
    phase (in = enter, out = exit, keyframes and marquee = loop) on their program's clock: no retime."""
    root = parse(src)
    warn = [] if warn is None else warn
    v3 = pdom == 3
    for n in [root] + list(walk(root)):  # <deff> (docs/11 3): out of the tree before CSS, kept on its parent
        dk = [k for k in n.kids if k.tag == "deff"]
        if dk and not v3:
            raise DomError(f"{where(dk[0])}: <deff> cần --pdom 3")
        if dk:
            n.deffs, n.kids = dk, [k for k in n.kids if k.tag != "deff"]
    sc, ids = Scene(), {}
    sc.v3, sc.info, sc.themes, sc.decls, sc.natives, sc.qr_ids = v3, info, {}, [], [], set()
    sc.bindings = []  # DOM 2: {{ }} and bind-* found while laying out, for script.compile_scene
    sc.deffs = []  # (element, catalog entry) of every native effect instance, document order
    cat_state = {}  # the catalog, loaded at the first effect
    cur, lives = dict(prog=None), []  # the program being laid out (None: outside every program); (program, video|stream)
    scripted = any(n.tag == "script" for n in walk(root))  # then script.py translates every {{ }} and bind-*
    if pdom == 3 and info:  # DOM 2: the scripts were taken out of the text by normalize_v2 (compiled from info); {{ }}
        scripted = True  # and bind-* are accepted without one (fields of <description>): compiled when there are any
    scr = kids(root, ("screen",))
    if len(scr) != 1:
        raise DomError("cần đúng một <screen>")
    allow(scr[0], ())
    top = kids(scr[0], ("head", "program", "script"))
    multi = sum(k.tag == "program" for k in top) > 1  # programs in turn: content cycles default to the program's dur
    heads = [k for k in top if k.tag == "head"]
    if len(heads) != 1:
        raise DomError("cần đúng một <head> có <meta hardware width height>")
    head, hw, css = heads[0], None, []
    allow(head, ())
    for m in kids(head, ("meta", "title", "style")):
        allow(m, HW if "hardware" in m.attrs else ("dom", "lang", "timezone") if m.tag == "meta" else ())
        if m.tag == "meta" and len(m.attrs) != 1 and "hardware" not in m.attrs:
            raise DomError(f"{where(m)}: mỗi <meta> một thông tin (dom, lang, timezone, hardware)")
        if m.kids:
            raise DomError(f"{where(m)}: không lồng thẻ")
        hw = m if "hardware" in m.attrs else hw
        css += [m] if m.tag == "style" else []
    if hw is None:
        raise DomError("thiếu <meta hardware width height>")
    w = where(hw)
    sc.W = intval(hw.attrs.get("width", ""), w, 1, 4096, "width")
    sc.H = intval(hw.attrs.get("height", ""), w, 1, 4096, "height")
    if size:
        sc.W, sc.H = size
    sc.pitch = pitch_dmm(hw.attrs.get("pitch", ""), w)
    modw, modh = sc.W, sc.H
    panel = hw.attrs.get("panel", "")
    if re.fullmatch(r"[A-Za-z]*[\d.]+-\d+x\d+", panel):
        modw, modh = (int(x) for x in panel.split("-", 1)[1].split("x"))
    # head as written, minus <style> (keyframes become records; --unpack writes them back)
    hb, pos = [], head.inner
    for s in css:
        hb.append(src[pos:s.off])
        pos = src.index(">", s.inner_end) + 1
    sc.head = ("".join(hb) + src[pos:head.inner_end]).encode()
    if v3:  # role themes (docs/09 6): the default resolves the tree, the others come back as differences
        kfs, framework, lw, removed = CSS.resolve(root, sc.W, sc.H, css, kf_block, Node, packages=packages,
                                                  themes=sc.themes)
    else:
        kfs, framework, lw, removed = CSS.resolve(root, sc.W, sc.H, css, kf_block, Node)
    warn += lw
    faces = {f["family"]: f for f in getattr(root, "font_faces", [])}  # @font-face of the scene (css.py), by family
    ttf_ids = {}  # (family, px) -> font record id 3..

    def ttf_font(face, size, w):
        """font record id of @font-face `face` at font-size `size`: info["ttf"] (the v2 compiler's TtfFont, Pillow)
        opens the file, relative to info["assets"] (the compiler's --assets), else the .dom's directory"""
        m = re.fullmatch(r"([0-9]+)(?:px)?", size.strip())
        if not m or not 4 <= int(m.group(1)) <= 128:
            raise DomError(f"{w}: font-size '{size}': số px 4..128")
        key = (face["family"], int(m.group(1)))
        if key not in ttf_ids:
            at = f"{face['w']} dòng {face['line']}: @font-face '{face['family']}'"
            mk = (info or {}).get("ttf")
            if mk is None:
                raise DomError(f"{at}: font TTF/OTF chỉ với compiler v2 (v2/compiler/dom2pdp.py)")
            path = os.path.join((info or {}).get("assets") or base_dir or ".", face["src"])
            if not os.path.isfile(path):
                raise DomError(f"{at}: thiếu file {face['src']} ({path})")
            if len(ttf_ids) >= 253:
                raise DomError(f"{at}: quá 253 cặp font @font-face / font-size")
            try:
                f = mk(path, key[1], face["ranges"])
            except (OSError, ValueError) as ex:
                raise DomError(f"{at}: {ex}") from None
            ttf_ids[key] = 3 + len(ttf_ids)
            sc.ttf[ttf_ids[key]] = f
        return ttf_ids[key]

    def tpx(text, font):
        return sc.ttf[font].text_px(text) if font > 2 else text_px(text, font)

    def lineh(font):
        return sc.ttf[font].line_h if font > 2 else LINE_H[font]
    script_src = src  # what script.py reads: elements removed at this size (class hidden) are blanked out
    for n in removed:
        end = src.index(">", n.inner_end) + 1 if n.inner_end else n.inner
        script_src = script_src[:n.off] + re.sub(r"[^\n]", " ", script_src[n.off:end]) + script_src[end:]

    def ident(n, eid=None):
        eid = n.attrs.get("id") if eid is None else eid
        if eid is None:
            raise DomError(f"{where(n)}: thiếu id; chạy: prepare.py <file.dom> --assign-ids")
        if not (1 <= len(eid) <= 63 and all(0x21 <= ord(c) <= 0x7E for c in eid)):
            raise DomError(f"{where(n)}: id phải 1..63 ký tự ASCII in được, không dấu cách")
        if eid in ids:
            raise DomError(f"{where(n)}: id '{eid}' trùng với dòng {ids[eid].line}")
        ids[eid] = n
        return eid

    def elem(n, eid, kind, parent, box, zkey, **kw):
        e = dict(id=eid, uid=fnv(eid.encode()), line=n.line, kind=kind, parent=parent, x=box[0], y=box[1], w=box[2],
                 h=box[3], sx=0, sy=0, alpha=255, color=0, text=b"", cap=0, bind=b"", asset=None, hidden=False,
                 anims=[], param=0, zkey=zkey, z=0, font=0, style=0)
        e.update(kw)
        sc.els.append(e)
        return e

    def on(n, e):
        for k, v in n.attrs.items():
            if k.startswith("on") and len(k) > 2:
                if not v.strip() or len(k) - 2 > 255 or len(v.encode()) > 65535:
                    raise DomError(f"{where(n)}: sự kiện {k} rỗng hoặc quá dài")
                name = k[2:]
                sc.events.append((e["uid"], EVENTS.index(name) + 1 if name in EVENTS else 0, name.encode(), v.encode()))

    def anim_keys(n, e, spec):
        w = where(n)
        name, times, reps, ease = None, [], 1, A_EASE
        for t in spec.split():
            if re.fullmatch(r"\d+(\.\d+)?m?s", t):
                times.append(ms(t, w))
            elif t == "infinite":
                reps = 0
            elif t.isdigit():
                reps = intval(t, w, 1, 255, "số lần lặp")
            elif t in ("linear", "ease", "ease-in-out"):
                ease = 0 if t == "linear" else A_EASE  # ponytail: CSS 'ease' plays as smoothstep, like ease-in-out
            elif name is None and t in kfs:
                name = t
            else:
                raise DomError(f"{w}: animation: '{t}' chưa có trong tập con (hoặc thiếu @keyframes)")
        if name is None or len(times) not in (1, 2) or times[0] == 0:
            raise DomError(f"{w}: animation cần 'tên thời_gian [linear|ease-in-out] [n|infinite] [trễ]'")
        if e["anims"]:
            raise DomError(f"{w}: animation cùng in/out/marquee trên một phần tử chưa hỗ trợ")
        dur, delay = times[0], times[1] if len(times) == 2 else 0
        rest = {P_ALPHA: e["alpha"], P_X: e["x"], P_Y: e["y"], P_COLOR: e["color"], P_SCALE: 256}
        tracks = {}
        for pm, decls in kfs[name]:
            for k, v in decls.items():
                for prop, val in key_value(k, v, e, w):
                    tracks.setdefault(prop, {})[pm] = val
        for prop in sorted(tracks):
            keys = tracks[prop]
            keys.setdefault(0, rest[prop])  # CSS: a missing 0% / 100% frame is the element's own value
            keys.setdefault(1000, rest[prop])
            pts = sorted(keys.items())
            for (p0, v0), (p1, v1) in zip(pts, pts[1:]):
                t0, t1 = dur * p0 // 1000, dur * p1 // 1000
                e["anims"].append((prop, ease | A_TRACK | PH_LOOP, reps, 0 if v3 else R_KEYS, v0, v1, delay + t0,
                                   t1 - t0, dur))

    def border(n, eid, parent, box, zkey, typ, bw, col, sp):
        if typ not in BORDERS:
            raise DomError(f"{where(n)}: viền '{typ}' chưa có ({', '.join(BORDERS)})")
        return elem(n, eid, K_BORDER, parent["uid"], box, zkey, color=col, hidden=parent["hidden"],
                    param=bw | (BORDERS.index(typ) + 1) << 8 | sp << 16)

    def border_tag(b, parent, box, zkey):
        allow(b, ("id", "type", "width", "color", "speed"), ev=True)
        w = where(b)
        e = border(b, ident(b), parent, box, zkey, b.attrs.get("type", "solid"),
                   intval(b.attrs.get("width", "1"), w, 1, 255, "width"), color(b.attrs.get("color", "#ffffff"), w),
                   intval(b.attrs.get("speed", "8"), w, 1, 16, "speed"))
        on(b, e)

    def content(c, a, zkey):
        """content_ and then the native effects written in it (under: just below it, over / filter: just above)."""
        plan = deff_plan(c, c.attrs.get("id") or "?", c.tag in TEXT_TAGS + ("marquee", "img", "video")) \
            if getattr(c, "deffs", None) else []
        content_(c, a, zkey)
        e = c.el_
        if plan and getattr(c, "split", None) and any(x["layer"] == DEFF_LAYERS["filter"] for x in plan):
            raise DomError(f"{where(c)}: filter trên chữ text-split chưa có (mỗi mảnh là một phần tử)")
        deff_emit(plan, (1, 2, 3), a["uid"] if getattr(c, "split", None) else e["uid"],
                  (e["x"], e["y"], e["w"], e["h"]), lambda lay, i: (zkey[0], zkey[1] + (-0.5 if lay == 1 else 0.5), i),
                  e["hidden"])

    def content_(c, a, zkey):
        w, tag = where(c), c.tag
        timing = ("in", "out", "speed", "delay", "dur", "stay", "keep")
        if tag in TEXT_TAGS:
            allow(c, ("id", "style", "hidden", "datastream", "default", "max") + timing, ev=True, bind=scripted)
        elif tag == "marquee":
            allow(c, ("id", "style", "hidden", "datastream", "default", "max", "speed", "direction", "gap"), ev=True,
                  bind=scripted)
        elif tag == "qr":
            allow(c, ("id", "style", "hidden", "value", "level", "module"), ev=True)
        elif tag == "canvas":
            allow(c, ("id", "style", "hidden", "sheet", "sheet-size", "tile"), ev=True, bind=scripted)
        else:  # img / video / stream (ADR-0141 section 1)
            own = {"img": ("src", "width", "height", "fit"), "video": ("src", "width", "height", "fit", "loop", "fps"),
                   "stream": ("src", "fit")}[tag]
            allow(c, ("id", "style", "hidden") + own + timing, ev=True, bind=scripted)
        cid = ident(c)
        if v3:
            for k, v in c.attrs.items():
                if k.startswith("bind-"):
                    sc.bindings.append(dict(target=cid, prop=k[5:].replace("-", "_"), src=v, line=c.line,
                                            where=f"#{cid}"))
        if c.kids and not getattr(c, "split", None):
            raise DomError(f"{w}: tập con: nội dung không lồng thẻ")
        tstyle = ("vertical-align", "white-space", "text-overflow")
        st = style(c, ("color", "opacity", "text-align", "animation", "font-family", "font-size") + tstyle if tag in TEXT_TAGS else
                   ("color", "opacity", "animation", "text-align", "font-family") if tag == "marquee" else ("background",) if tag == "canvas" else ("color", "background", "opacity") if tag == "qr" else
                   ("background", "opacity", "animation"))
        box = (a["x"], a["y"], a["w"], a["h"])
        e = elem(c, cid, K_TEXT, a["uid"], box, zkey, hidden=a["hidden"] or "hidden" in c.attrs,
                 alpha=opacity(st.get("opacity", "1"), w))
        c.el_ = e
        on(c, e)
        speed = intval(c.attrs.get("speed", "8"), w, 1, 16, "speed")
        if tag == "qr":  # static QR: a light rect over the whole box (quiet zone) + the dark modules as merged rects
            if c.text.strip():
                raise DomError(f"{w}: <qr> không chứa chữ (dùng value=)")
            value, level = c.attrs.get("value", ""), c.attrs.get("level", "M")
            if not value or level not in ("L", "M"):
                raise DomError(f"{w}: <qr> cần value= khác rỗng và level L|M")
            m = QR.matrix(value, level, lambda t: DomError(f"{w}: {t}"))
            sc.qr_ids.add(cid)
            n, side = len(m), min(e["w"], e["h"])
            mod = intval(c.attrs.get("module", str(max(side // (n + 4), 1))), w, 1, 255, "module")
            if (n + 4) * mod > side:
                raise DomError(f"{w}: QR {n}x{n} module {mod} cần hộp {(n + 4) * mod} px (2 module viền sáng mỗi bên), "
                               f"hộp {e['w']}x{e['h']}")
            e.update(kind=K_RECT, color=color(st.get("background", "#ffffff"), w))
            ox, oy, fg = e["x"] + (e["w"] - n * mod) // 2, e["y"] + (e["h"] - n * mod) // 2, color(st.get("color", "#000000"), w)
            for i, (x, y, rw, rh) in enumerate(QR.rects(m)):
                elem(c, ident(c, f"{cid}.{i}"), K_RECT, e["uid"], (ox + x * mod, oy + y * mod, rw * mod, rh * mod), zkey,
                     hidden=e["hidden"], color=fg)
            add_tracks(c, e)
            return
        if tag == "canvas":  # drawing surface of a script: background = first colour and colour after a failure
            e.update(kind=K_CANVAS, color=color(st.get("background", "#000000"), w))
            if "sheet" in c.attrs:  # sprite sheet asset (kind 2), tile size in param
                try:
                    sw, sh = (int(v) for v in c.attrs.get("sheet-size", "").split("x"))
                    tw, th = (int(v) for v in c.attrs.get("tile", "8x8").split("x"))
                except ValueError:
                    raise DomError(f"{w}: sheet-size='WxH' và tile='WxH' cần số") from None
                if not (1 <= sw <= 4096 and 1 <= sh <= 4096 and 1 <= tw <= 255 and 1 <= th <= 255):
                    raise DomError(f"{w}: sheet-size 1..4096, tile 1..255")
                e.update(asset=(c.attrs["sheet"], 2, sw, sh), param=tw | th << 8)
            elif "sheet-size" in c.attrs or "tile" in c.attrs:
                raise DomError(f"{w}: sheet-size/tile cần sheet=")
            if c.text.strip():
                raise DomError(f"{w}: <canvas> không chứa chữ")
            add_tracks(c, e)
            return
        marq = getattr(c, "marquee", None) or (("left", 0) if tag == "marquee" else None)
        if tag == "marquee" and not getattr(c, "marquee", None):
            marq = (c.attrs.get("direction", "left"), intval(c.attrs.get("gap", "0"), w, 0, 4096, "gap"))
            if marq[0] not in ("left", "right", "up", "down"):
                raise DomError(f"{w}: direction left|right|up|down")
        if tag in TEXT_TAGS or tag == "marquee":
            text = " ".join(c.text.split())
            dynamic = "{{" in text
            bind = c.attrs.get("datastream", "")
            if bind and v3:
                raise DomError(f"{w}: datastream: .pdom 3 không có liên kết trường trong bản ghi "
                               "(dùng <script>, data.x)")
            if bind and not re.fullmatch(r"[\x21-\x3a\x3c-\x7e]{1,255}", bind):
                raise DomError(f"{w}: datastream chỉ nhận một tên trường (ASCII, không dấu cách, không ';')")
            if dynamic and not scripted:
                raise DomError(f"{w}: biểu thức {{{{ }}}} cần <script> trong scene (hoặc dùng datastream=)")
            if dynamic:  # script.py writes the text; the record keeps only its box, colour and cap
                if v3:
                    sc.bindings.append(dict(target=cid, prop="text", src=text, line=c.line, where=f"#{cid}"))
                text = ""
            if c.attrs.get("default") and not text:
                text = " ".join(c.attrs["default"].split())
            live = bool(bind or dynamic)  # the width is only known on the board
            fw = getattr(c, "framework", False)
            fam = st.get("font-family", "auto" if fw and tag != "marquee" else "5x7").strip("'\" ").lower()
            if fam in faces:  # @font-face: TTF/OTF at font-size (px, default 16), baked by the v2 compiler
                font = ttf_font(faces[fam], st.get("font-size", "16px"), w)
            elif fam == "auto":  # largest font whose line fits the box height, and its width too if it can
                fits = [f for f in (2, 1, 0) if LINE_H[f] <= e["h"]] or [0]
                font = next((f for f in fits if live or text_px(text, f) <= e["w"]), fits[0])
            elif fam not in FONTS:
                raise DomError(f"{w}: font-family '{fam}' không có ({', '.join(FONTS + ('auto',) + tuple(faces))})")
            else:
                font = FONTS.index(fam)
            if "font-size" in st and font < 3:
                warn.append((cid, f"font-size bỏ qua: font {FONTS[font]} có cỡ cố định (font-size cho font @font-face)"))
            align = st.get("text-align", "left")
            if align not in ALIGN:
                raise DomError(f"{w}: text-align '{align}' chưa hỗ trợ")
            if font and tag == "marquee":
                raise DomError(f"{w}: marquee chỉ với font 5x7")
            if marq and font:  # pixel fonts: the runtime scrolls a line that does not fit (RT_OVER_SCROLL)
                if marq != ("left", 0):
                    raise DomError(f"{w}: marquee {marq[0]}/gap chỉ với font 5x7 (font pixel chạy chữ trái, 32 px/s)")
                st.setdefault("text-overflow", "scroll")
                marq = None
            over = st.get("text-overflow")
            if over == "none":  # framework opt-out: no overflow handling (5x7: Studio aligns it, like a legacy scene)
                over, fw = None, False
            if over is None and fw and not marq and live and v3:
                pass  # DOM 2: live text is cut by its box, left aligned (the card does not know its width ahead)
            elif over is None and fw and not marq and (live or tpx(text, font) > e["w"]):
                over = "shrink" if live and font == 2 else "scroll"  # cut text scrolls; pixel16 live text shrinks
            if over is not None and over not in OVERFLOW:
                raise DomError(f"{w}: text-overflow '{over}' không có ({', '.join(OVERFLOW)})")
            valign = st.get("vertical-align", "middle")
            if valign not in VALIGN:
                raise DomError(f"{w}: vertical-align '{valign}' không có (top, middle, bottom)")
            if st.get("white-space", "nowrap") not in ("normal", "nowrap"):
                raise DomError(f"{w}: white-space normal|nowrap")
            wrap = st.get("white-space") == "normal"
            boxed = bool(font or over or wrap or "vertical-align" in st)  # laid out by the runtime (rt_text_box)
            if marq and boxed:
                raise DomError(f"{w}: marquee cùng text-overflow/white-space/vertical-align chưa hỗ trợ")
            if dynamic and not boxed and (marq or ALIGN[align]):
                raise DomError(f"{w}: chữ có {{{{ }}}} ở font 5x7: chưa hỗ trợ marquee/text-align "
                               "(độ rộng chỉ biết lúc chạy; dùng font-family pixel8/pixel16)")
            if marq and (c.attrs.get("in") or c.attrs.get("out")):
                raise DomError(f"{w}: chữ chạy (marquee) không có in/out")
            n = len(text)
            cap = max(n, intval(c.attrs.get("max", "0"), w, 0, MAX_CAP, "max"), BIND_CAP if live else 1)
            if cap > MAX_CAP:
                raise DomError(f"{w}: chữ dài quá {MAX_CAP} ký tự")
            if not text.isascii() and not font:
                warn.append((cid, "font 5x7 hiện chữ tiếng Việt không dấu (dùng font-family pixel8/pixel16)"))
            e.update(text=text.encode(), cap=cap, bind=bind.encode(), color=color(st.get("color", "#ffffff"), w),
                     font=font)
            if getattr(c, "split", None):
                e["_align"] = ALIGN[align]
            tw = n * FONT_W
            if not live and not marq and over in (None, "clip") and not wrap and tpx(text, font) > e["w"]:
                warn.append((cid, f"chữ rộng {tpx(text, font)} px > hộp {e['w']} px: bị cắt"))
            if over == "scroll" and not live and tpx(text, font) > e["w"]:
                warn.append((cid, f"chạy chữ: rộng {tpx(text, font)} px > hộp {e['w']} px", "info"))
            if lineh(font) > e["h"] and not marq:
                warn.append((cid, f"dòng chữ cao {lineh(font)} px > hộp {e['h']} px: bị cắt"))
            if font > 2 and sc.ttf[font].missing(text):
                warn.append((cid, f"font '{fam}' không có ký tự {''.join(sc.ttf[font].missing(text))}: hiện ô thay thế"))
            if boxed:  # the runtime lays it out (rt_text_box): alignment flags, overflow
                e["style"] = ALIGN[align] | VALIGN[valign] | (RT_WRAP if wrap else 0) | \
                    (OVERFLOW.index(over) if over else 0) << 8
            else:  # 5x7: Studio aligns through the read position
                e["sx"] = {1: -((e["w"] - tw) // 2), 2: -(e["w"] - tw)}.get(ALIGN[align], 0) if tw < e["w"] else 0
                e["sy"] = -((e["h"] - FONT_H) // 2) if e["h"] > FONT_H else 0
            if marq:  # enters at one edge, leaves at the other, forever; gap: extra blank between passes
                d, gap = marq
                ln, size = (tw, e["w"]) if d in ("left", "right") else (FONT_H, e["h"])
                a0, b0 = (-size, ln + gap) if d in ("left", "up") else (ln + gap, -size)
                prop = P_SRC_X if d in ("left", "right") else P_SRC_Y
                e["sx" if prop == P_SRC_X else "sy"] = a0
                e["anims"].append((prop, A_REPEAT | PH_LOOP, 0, 0 if v3 else R_SCROLL, a0, b0, 0,
                                   scroll_ms(size + ln + gap, speed, sc.pitch), 0))
        else:
            fit = c.attrs.get("fit", "none" if tag == "img" else "cover")
            if fit not in FITS:
                raise DomError(f"{w}: fit '{fit}' không có ({', '.join(FITS)})")
            e["fit"] = FITS.index(fit)
            e["pdp_only"] = [f"<{tag}>"] if tag == "stream" else [k for k in ("fit", "loop", "fps") if k in c.attrs]
            if tag == "stream":
                if c.attrs.get("src", "rt") != "rt":
                    raise DomError(f"{w}: <stream> src chỉ nhận rt (kênh rt_canvas của card)")
                e.update(kind=K_STREAM, color=color(st.get("background", "#202020"), w))
            else:
                if "src" not in c.attrs:
                    raise DomError(f"{w}: thiếu src")
                aw = intval(c.attrs.get("width", str(e["w"])), w, 1, 4096, "width")
                ah = intval(c.attrs.get("height", str(e["h"])), w, 1, 4096, "height")
                e.update(kind=K_IMAGE if tag == "img" else K_VIDEO, asset=(c.attrs["src"], int(tag == "video"), aw, ah),
                         color=color(st.get("background", "#202020"), w))
            if tag == "video":  # loop 0: play once, hold the last frame; fps 0: the source's (the baker clamps)
                e.update(loop=intval(c.attrs.get("loop", "1"), w, 0, 1, "loop"),
                         fps=intval(c.attrs["fps"], w, 1, 60, "fps") if "fps" in c.attrs else 0)
            if tag != "img":
                lives.append((cur["prog"], e))
        if not marq:  # item timing: in, hold, out; the area plays its one item again every `dur`
            item_fx(c, e, st, speed)
        else:
            if "animation" in st:
                anim_keys(c, e, st["animation"])
            add_tracks(c, e)
        if getattr(c, "split", None):
            split_spans(c, a, zkey, e, timing)

    def catalog():
        if "cat" not in cat_state:
            path = find_catalog((info or {}).get("deff_catalog"), packages)
            cat_state.update(cat=load_catalog(path) if path else None, path=path)
        return cat_state["cat"], cat_state["path"]

    def deff_ref(name, ver, w):
        """kind/name and a version (written, else the pin's) -> catalog entry; the pin must match (docs/11 3)."""
        pins = info["desc"]["packages"] if info else {}
        pin = pins.get(name)
        if ver is None:
            if pin is None:
                cat, path = catalog()
                if cat is not None and name not in cat:  # a name the catalog does not know: the closest ones first
                    deff_entry(cat, path, name, None, w)
                raise DomError(f"{w}: hiệu ứng {name} chưa ghim phiên bản: thêm {name}: {{version, sha256}} vào "
                               "packages: của <description> (prepare.py --lock)")
            ver = pin["version"]
        ent = deff_entry(*catalog(), name, ver, w)
        if pin is None:
            raise DomError(f"{w}: hiệu ứng {name}@{ver} chưa ghim trong packages: của <description> "
                           "(prepare.py --lock)")
        if pin["version"] != ver:
            raise DomError(f"{w}: hiệu ứng {name}@{ver} khác bản ghim {pin['version']}")
        if pin["sha256"] != ent["content_id"]:
            raise PackageHashError([(name, ver, pin["sha256"], ent["content_id"], "deff")])
        return ent

    def seed_of(v, w):
        if not re.fullmatch(r"[0-9]{1,10}", v) or int(v) > 0xFFFFFFFF:
            raise DomError(f"{w}: seed '{v}' cần số 0..4294967295")
        return int(v)

    def deff_plan(n, hid, content):
        """The native effects of node n, in order: its <deff> children, then css.py n.fx (fx-background -> under,
        effect -> over, fx-border -> over). -> [dict(node, eid, name, ent, layer, seed, alpha, hidden)].
        content: n draws content (text, img, video), so a filter may sit on it."""
        out = []
        for d in getattr(n, "deffs", []):
            w = where(d)
            allow(d, ("src", "id", "layer", "seed", "class", "style", "hidden", "input", "z"))  # class: css.py's
            mr = DEFF_REF.fullmatch(d.attrs.get("src", ""))
            if not mr:
                raise DomError(f"{w}: cần src=\"loại/tên@X.Y.Z\" (loại {'|'.join(DEFF_KINDS)}), vd effect/snow@1.0.1")
            lay = d.attrs.get("layer")
            if lay is not None and lay not in ("under", "over"):
                raise DomError(f"{w}: layer under|over (không đổi được thành filter)")
            st = style(d, ("opacity", "mask"))
            ins = [x.strip() for x in d.attrs["input"].split(",")] if "input" in d.attrs else []
            if not all(ASSET_REF.fullmatch(x) for x in ins) or len(ins) > 2:
                raise DomError(f"{w}: input=\"asset:tên[, asset:tên]\" (tối đa 2 asset)")
            mk = None
            if "mask" in st:
                mm = re.fullmatch(r"url\(\s*(asset:[\x21-\x7e]{1,57}?)\s*\)", st["mask"])
                if not mm or not ASSET_REF.fullmatch(mm.group(1)):
                    raise DomError(f"{w}: mask: url(asset:tên)")
                mk = mm.group(1)
            out.append(dict(node=d, w=w, eid=d.attrs.get("id"), name=mr.group(1), ver=mr.group(2), layer=lay,
                            seed=seed_of(d.attrs["seed"], w) if "seed" in d.attrs else None,
                            alpha=opacity(st.get("opacity", "1"), w), hidden="hidden" in d.attrs, inputs=ins,
                            mask=mk, z=intval(d.attrs["z"], w, -32768, 32767, "z") if "z" in d.attrs else None))
        fx = getattr(n, "fx", None) or {}
        for prop, kind, lay in FX_SHORT:
            for call in fx.get(kind, []):
                w = f"dòng {call['line']} #{hid} {call['origin']}: {prop}: {call['name']}"
                if call["args"] or set(call["named"]) - {"seed"}:
                    raise DomError(f"{w}: hiệu ứng native không nhận tham số; dùng biến thể khác tên (chỉ seed N)")
                nm, ver = call["name"], None
                if "/" in nm or "@" in nm:  # a full name: as written
                    mr = DEFF_REF.fullmatch(nm) or re.fullmatch(r"((?:effect|background|border|text)/[a-z0-9][a-z0-9-]*)()", nm)
                    if not mr:
                        raise DomError(f"{w}: tên '{nm}' sai (tên, hoặc loại/tên@X.Y.Z)")
                    nm, ver = mr.group(1), mr.group(2) or None
                else:
                    nm = f"{kind}/{nm}"
                out.append(dict(node=n, w=w, eid=None, name=nm, ver=ver, layer=lay,
                                seed=seed_of(call["named"]["seed"], w) if "seed" in call["named"] else None,
                                alpha=255, hidden=False, short=True, inputs=[], mask=None))
        for i, x in enumerate(out):
            x["ent"] = deff_ref(x["name"], x["ver"], x["w"])
            x["ver"] = x["ent"]["version"]
            lay = x["ent"]["layer"]
            if x["layer"] is not None:
                if lay == DEFF_LAYERS["filter"]:
                    raise DomError(f"{x['w']}: {x['name']} là filter (thay nội dung): " +
                                   ("viết <deff src=…> trong phần tử chữ/ảnh" if x.get("short") else
                                    "không đổi được lớp"))
                lay = DEFF_LAYERS[x["layer"]]
            if lay == DEFF_LAYERS["filter"] and not content:
                raise DomError(f"{x['w']}: {x['name']} là filter: phải là con của phần tử có nội dung (text, img, "
                               "video)")
            x["layer"] = lay
            ik = x["ent"]["input_kind"]
            if len(x["inputs"]) != len(ik):
                raise DomError(f"{x['w']}: {x['name']}@{x['ver']} cần {len(ik)} asset đầu vào (" +
                               (", ".join({1: "mask8", 2: "rgb"}[k] for k in ik) or "không có") +
                               f"), có {len(x['inputs'])}" + ("" if x.get("short") else " (input=\"asset:…\")"))
            if x["eid"] is None:
                x["eid"] = f"{hid}.deff{i}"
        return out

    def deff_emit(plan, layers, parent, pbox, zkey, hidden):
        """Records (kind 11) of the planned effects whose layer is in `layers`. zkey(layer, i) -> the z key of the
        i-th. Box: a <deff>'s own box from CSS (css.py n.abs: top/left/right/bottom/width/height in its parent's box),
        else the parent's box pbox; z: CSS z-index (attribute z) replaces the first part of the key; tracks: css.py's,
        as on any element."""
        for i, x in enumerate(plan):
            if x["layer"] not in layers:
                continue
            nd = x["node"]
            own = nd.tag == "deff"
            box = tuple(nd.abs) if own and hasattr(nd, "abs") else pbox
            zk = zkey(x["layer"], i)
            if x.get("z") is not None:
                zk = (x["z"],) + tuple(zk[1:])
            eid = ident(nd, x["eid"])
            bw, bh = box[2], box[3]  # inputs and mask: baked to the box, in the format the effect reads
            e = elem(nd, eid, K_DEFF, parent, box, zk, hidden=hidden or x["hidden"],
                     alpha=x["alpha"], color=fnv(eid.encode()) if x["seed"] is None else x["seed"], param=x["layer"],
                     asset=(f"{x['name']}@{x['ver']}", A_DEFF, 0, 0),
                     inputs=[(a, A_MASK8 if k == 1 else 0, bw, bh) for a, k in zip(x["inputs"], x["ent"]["input_kind"])],
                     mask=(x["mask"], A_MASK8, bw, bh) if x["mask"] else None)
            if own:
                add_tracks(nd, e)
            sc.deffs.append((e, x["ent"]))


    def add_tracks(n, e):
        """n.tracks from css.py (@track, docs/09 9): [{prop, keys [(permille, value)], dur_ms, delay_ms, phase, repeat,
        ease, relative, line}] -> step records of e with the phase / relative flags (.pdom 3 only)."""
        tr = getattr(n, "tracks", None)
        if not tr:
            return
        if not v3:
            raise DomError(f"{where(n)}: track (@track) cần --pdom 3")
        for t in tr:
            w = f"dòng {t.get('line', n.line)} {where(n)[where(n).index('<'):]}"
            pr, role = t.get("prop"), 0
            if isinstance(pr, str) and pr.startswith("fx:") and pr[3:] in FX[1:]:
                prop, role, lo, hi = P_FX_T, FX.index(pr[3:]) << 3, 0, 32768
            elif pr in TRACK_PROPS:
                prop, lo, hi = TRACK_PROPS[pr], -(1 << 31), (1 << 31) - 1
            else:
                raise DomError(f"{w}: track: thuộc tính '{pr}' không có ({', '.join(TRACK_PROPS)}, fx:<hiệu ứng>)")
            keys, dur, delay = t.get("keys"), t.get("dur_ms"), t.get("delay_ms", 0)
            ph, rep_ = t.get("phase"), t.get("repeat", 1)
            pct = t.get("pct")  # a text-split piece: 'N%' keys measured on the piece's own box (css.py had the line's)
            if pct and pr in TRACK_PROPS and pr not in ("alpha", "color") and isinstance(keys, (list, tuple)) and \
                    len(pct) == len(keys):
                dim = e["w"] if pr in ("x", "src_x", "clip_x", "clip_w") else e["h"]
                keys = [(k[0], math.floor(Fraction(pc) * dim / 100)) if pc is not None else k
                        for k, pc in zip(keys, pct)]
            toks = t.get("tokens") if pr == "color" and sc.themes.get("default") else None  # follow a theme
            if ph not in PHASES:
                raise DomError(f"{w}: track: phase {'|'.join(PHASES)}")
            if not (isinstance(dur, int) and 1 <= dur <= 0x7FFFFFFF and isinstance(delay, int) and
                    0 <= delay <= 0x7FFFFFFF - dur):
                raise DomError(f"{w}: track: dur_ms 1..2^31-1, delay_ms >= 0")
            if not (isinstance(rep_, int) and 0 <= rep_ <= 255):
                raise DomError(f"{w}: track: repeat 0..255 (0 = mãi)")
            if not (isinstance(keys, (list, tuple)) and keys and all(
                    isinstance(k, (list, tuple)) and len(k) == 2 and isinstance(k[0], int) and isinstance(k[1], int)
                    and 0 <= k[0] <= 1000 and lo <= k[1] <= hi for k in keys) and
                    [k[0] for k in keys] == sorted({k[0] for k in keys})):
                raise DomError(f"{w}: track: keys [(phần nghìn 0..1000 tăng ngặt, giá trị trong {lo}..{hi})]")
            fl = A_TRACK | PHASES[ph] | (A_EASE if t.get("ease") else 0) | (A_REL if t.get("relative") else 0)
            if toks and len(toks) == len(keys) and any(x in THEME_TOKENS for x in toks):
                # THEMES 1.1 token index in an end with bit 31 (A_TOKEN): the board takes the current theme's colour
                keys = [(k[0], -0x80000000 + THEME_TOKENS.index(x) if x in THEME_TOKENS else k[1])
                        for k, x in zip(keys, toks)]
                fl |= A_TOKEN
            if len(keys) == 1:
                e["anims"].append((prop, fl, rep_, role, keys[0][1], keys[0][1], delay, 0, dur))
            for (p0, v0), (p1, v1) in zip(keys, keys[1:]):
                t0, t1 = dur * p0 // 1000, dur * p1 // 1000
                e["anims"].append((prop, fl, rep_, role, v0, v1, delay + t0, t1 - t0, dur))

    def split_spans(c, a, zkey, e, timing):
        """text-split (docs/09 5): c emits no record; one text record per piece k, placed where k's text stands in
        c's laid-out line (char/word), or one line each (line)."""
        w, mode = where(c), c.split
        text, font, est, al = e["text"].decode(), e["font"], e["style"], e.pop("_align")
        if est >> 8 or est & RT_WRAP:
            raise DomError(f"{w}: text-split cùng text-overflow/white-space chưa hỗ trợ")
        sc.els.remove(e)

        def off(width):
            room = e["w"] - width
            return 0 if room <= 0 else room // 2 if al == 1 else room if al == 2 else 0
        x0 = e["x"] + off(tpx(text, font))
        for i, k in enumerate(c.kids):
            kw = where(k)
            allow(k, ("id", "style", "hidden") + timing)
            if k.kids or not hasattr(k, "split_off"):
                raise DomError(f"{kw}: chỉ các mảnh text-split (không lồng thẻ)")
            kst = style(k, ("color", "opacity", "text-align", "animation", "font-family", "font-size", "vertical-align",
                            "white-space", "text-overflow"))
            pw = tpx(k.text, font)
            if mode == "line":
                box = (e["x"] + off(pw), e["y"] + i * lineh(font), pw, lineh(font))
            else:
                box = (x0 + tpx(text[:k.split_off], font), e["y"], pw, e["h"])
            if len(k.text) > MAX_CAP:
                raise DomError(f"{kw}: mảnh dài quá {MAX_CAP} ký tự")
            ek = elem(k, ident(k), K_TEXT, a["uid"], box, zkey, hidden=e["hidden"] or "hidden" in k.attrs,
                      alpha=opacity(kst["opacity"], kw) if "opacity" in kst else e["alpha"], text=k.text.encode(),
                      cap=max(len(k.text), 1), color=color(kst["color"], kw) if "color" in kst else e["color"],
                      font=font, style=est & VALIGN_MASK if mode != "line" else 0)
            if not font and not ek["style"]:  # 5x7 aligned by Studio (as in content()): only the vertical centre
                ek["sy"] = -((ek["h"] - FONT_H) // 2) if ek["h"] > FONT_H else 0
            item_fx(k, ek, kst, intval(k.attrs.get("speed", c.attrs.get("speed", "8")), kw, 1, 16, "speed"))

    def item_fx(c, e, st, speed):
        """in / out / delay / dur / stay / keep of an item c onto its record e, and its keyframe animation."""
        w = where(c)
        tin, tout = c.attrs.get("in", ""), "" if "keep" in c.attrs else c.attrs.get("out", "")
        for t in (tin, tout):
            if t not in EFFECTS + ("", "static", "none"):
                raise DomError(f"{w}: hiệu ứng '{t}' chưa có ({', '.join(EFFECTS)})")
        dur = ms(c.attrs["dur"], w) if "dur" in c.attrs else 0
        if not dur and "stay" in c.attrs:
            dur = ms(c.attrs["stay"], w) + sum(3000 // speed for t in (tin, tout) if t in EFFECTS)
        e["param"] = dur  # 0 = default: 5 s, or the program's dur when the scene has several (retime)
        dur = dur or (not v3 and multi and sc.progs[-1]["dur"]) or 5000
        i_ms, o_ms = phases(speed, tin, tout, dur)
        delay = ms(c.attrs.get("delay", "0"), w)
        sx, sy, bw, bh, al = e["sx"], e["sy"], e["w"], e["h"], e["alpha"]
        if i_ms:
            prop, a0, b0 = {"fade": (P_ALPHA, 0, al), "move-left": (P_SRC_X, sx - bw, sx),
                            "move-right": (P_SRC_X, sx + bw, sx), "move-up": (P_SRC_Y, sy - bh, sy),
                            "move-down": (P_SRC_Y, sy + bh, sy)}.get(tin, (P_FX_T, 0, 32768))
            role = (0 if v3 else R_IN) | (FX.index(tin) << 3 if prop == P_FX_T else 0)
            if v3:  # enter phase: once per show of the program, from its start
                e["anims"].append((prop, A_EASE | PH_ENTER, 0, role, a0, b0, delay, i_ms, 0))
            else:
                e["anims"].append((prop, A_EASE, 0, role, a0, b0, delay, i_ms, dur))
        if o_ms:
            prop, a0, b0 = {"fade": (P_ALPHA, al, 0), "move-left": (P_SRC_X, sx, sx + bw),
                            "move-right": (P_SRC_X, sx, sx - bw), "move-up": (P_SRC_Y, sy, sy + bh),
                            "move-down": (P_SRC_Y, sy, sy - bh)}.get(tout, (P_FX_T, 32768, 0))
            role = (0 if v3 else R_OUT) | (FX.index(tout) << 3 if prop == P_FX_T else 0)
            if v3:  # exit phase: from the moment the program starts leaving
                e["anims"].append((prop, A_EASE | A_TRACK | PH_EXIT, 0, role, a0, b0, 0, o_ms, 0))
            else:
                e["anims"].append((prop, A_EASE | A_TRACK, 0, role, a0, b0, delay + dur - o_ms, o_ms, dur))
        if "animation" in st:
            anim_keys(c, e, st["animation"])
        add_tracks(c, e)
        io = sum(a[1] & 0x30 in (PH_ENTER, PH_EXIT) for a in e["anims"])  # in/out steps (attributes or motion-css)
        pdur = cur["prog"]["dur"] if v3 and cur["prog"] else 0
        if io and e["param"] and pdur > e["param"]:  # DOM 2: in/out play once per show of the program, not per cycle
            n = -(-pdur // e["param"]) * io
            if n > MAX_ANIMS:
                raise DomError(f"{w}: cycle {e['param']} ms trong program {pdur} ms = {n} bước vào/ra > {MAX_ANIMS}: "
                               "kéo dài cycle-/dur")
            warn.append((e["id"], f"dòng {c.line}: cycle {e['param']} ms ngắn hơn program {pdur} ms: vào/ra chạy một "
                         "lần mỗi lần program hiện, không lặp theo cycle", "warn"))

    def area(a, p, origin=(0, 0), pz=0):
        """origin: the parent's box (rect is relative to it); pz: the parent's z (default of a nested area)."""
        allow(a, ("id", "rect", "z", "style", "hidden"), ev=True)
        aid, w = ident(a), where(a)
        try:
            box = tuple(num(v, m, w) for v, m in zip(a.attrs["rect"].split(","), (modw, modh, modw, modh), strict=True))
        except (KeyError, ValueError):
            raise DomError(f"{w}: rect='x,y,w,h' sai hoặc thiếu") from None
        box = (box[0] + origin[0], box[1] + origin[1], box[2], box[3])
        if box[2] <= 0 or box[3] <= 0:  # with content: refused below (empty content box); alone: draws nothing
            warn.append((aid, f"dòng {a.line}: hộp {box[2]}x{box[3]} rỗng hoặc âm: không vẽ gì"))  # overflow: --check-sizes
        elif box[0] < 0 or box[1] < 0 or box[0] + box[2] > sc.W or box[1] + box[3] > sc.H:
            warn.append((aid, f"hộp {box[0]},{box[1]} {box[2]}x{box[3]} ra ngoài tấm {sc.W}x{sc.H}"))
        az = intval(a.attrs.get("z", str(pz)), w, -32768, 32767, "z")
        st = style(a, ("background", "opacity", "animation"))
        ks = kids(a, CONTENT + ("border", "area"))
        items = [k for k in ks if k.tag not in ("border", "area")]
        if len(items) > 1:
            raise DomError(f"{w}: tập con: mỗi area tối đa một nội dung (chạy lần lượt chưa hỗ trợ)")
        alpha = opacity(st.get("opacity", "1"), w)  # the board fades the area's content with it (rt_parent)
        kw = dict(hidden="hidden" in a.attrs or p["hidden"], alpha=alpha)
        if "background" in st:  # a rect; else a group (draws nothing, hides/fades its content)
            kw.update(color=color(st["background"], w))
        e = elem(a, aid, K_RECT if "background" in st else K_GROUP, p["uid"], box, (az, len(sc.els)), **kw)
        first = len(sc.els)
        plan = deff_plan(a, aid, False)
        deff_emit(plan, (1,), e["uid"], box, lambda lay, i: (az, len(sc.els)), e["hidden"])  # over its fill
        on(a, e)
        if "animation" in st:
            anim_keys(a, e, st["animation"])
        add_tracks(a, e)
        pt, pr, pb, pl = getattr(a, "pad", (0, 0, 0, 0))
        inner = (box[0] + pl, box[1] + pt, box[2] - pl - pr, box[3] - pt - pb)  # content box
        for c in items:
            if inner[2] <= 0 or inner[3] <= 0:
                raise DomError(f"{where(c)}: hộp nội dung rỗng ({inner[2]}x{inner[3]}) ở tấm {sc.W}x{sc.H}")
            content(c, dict(e, x=inner[0], y=inner[1], w=inner[2], h=inner[3]), (az, len(sc.els)))
        for b in ks:
            if b.tag == "border":
                border_tag(b, e, box, (az, len(sc.els)))
        for k in ks:
            if k.tag == "area":
                area(k, e, box[:2], az)
        deff_emit(plan, (2,), e["uid"], box, lambda lay, i: (az, len(sc.els)), e["hidden"])  # over all it holds
        carries.append((e, first, len(sc.els)))  # its content and child areas: sc.els[first:end]

    for s in top:
        if s.tag == "script":
            raise DomError(f"{where(s)}: <script> đặt trong <program> (sau <template>)")
    spans, carries = [], []  # elements of each program; areas and what is inside them
    glob = set()  # uids of DOM 2 elements outside every <program>
    for prog in (k for k in top if k.tag == "program"):
        if v3 and prog.attrs.get("id", "").startswith(GLOBAL):  # DOM 2 elements outside every <program>
            cur["prog"], first = None, len(sc.els)
            pk = kids(prog, ("template",))
            allow(pk[0], ())
            run = prog.attrs["id"][len(GLOBAL):]  # 0, 1, …: the runs of elements between programs
            hid = "scene" if run == "0" else f"scene{run}"
            plan = deff_plan(pk[0], hid, False)  # <deff> outside every <program>: the whole panel, always shown
            deff_emit(plan, (1,), 0, (0, 0, sc.W, sc.H), lambda lay, i: (-(1 << 31), len(sc.els)), False)
            for a in kids(pk[0], ("area",)):
                area(a, dict(uid=0, hidden=False))
            deff_emit(plan, (2,), 0, (0, 0, sc.W, sc.H), lambda lay, i: (1 << 31, len(sc.els)), False)
            glob.update(e["uid"] for e in sc.els[first:])
            continue
        allow(prog, ("id", "dur", "when", "next") if v3 else ("id", "dur", "repeat", "when"), ev=True)
        w = where(prog)
        p = elem(prog, ident(prog), K_PROGRAM, 0, (0, 0, 0, 0), None, hidden=False)
        first = len(sc.els)
        on(prog, p)
        when = prog.attrs.get("when", "")
        atoms = [" ".join(t.split()) for t in re.split(r"[&|!()]", when)]
        if "when" in prog.attrs and (not any(atoms) or not all(WHEN.fullmatch(t) for t in atoms if t)):
            raise DomError(f"{w}: when='{when}' sai cú pháp (time/date/weekday/:trạng_thái, & | ! ( ))")
        sc.progs.append(dict(uid=p["uid"], pid=p["id"], dur=ms(prog.attrs["dur"], w) if "dur" in prog.attrs else 0,
                             repeat=intval(prog.attrs.get("repeat", "0"), w, 0, 65535, "repeat"), when=when.encode(),
                             next=prog.attrs.get("next", "auto"), line=w, exit=0))
        cur["prog"] = sc.progs[-1]
        pk = kids(prog, ("template", "script"))
        tpl = [k for k in pk if k.tag == "template"]
        if len(tpl) != 1:
            raise DomError(f"{w}: cần đúng một <template>")
        for k in pk:
            if k.tag == "script":
                allow(k, ("for", "budget", "seed"))
                if sc.progs[0]["uid"] != p["uid"] and not v3:
                    raise DomError(f"{where(k)}: scene có script chỉ được một <program> (chưa hỗ trợ nhiều)")
        allow(tpl[0], ())
        plan = deff_plan(tpl[0], p["id"], False)  # the scene root's / a program's own effects: the whole panel
        deff_emit(plan, (1,), p["uid"], (0, 0, sc.W, sc.H), lambda lay, i: (-(1 << 31), len(sc.els)), False)
        for a in kids(tpl[0], ("area", "border")):
            if a.tag == "area":
                area(a, p)
            else:  # screen border while this program plays
                border_tag(a, p, (0, 0, sc.W, sc.H), (1 << 30, len(sc.els)))
        deff_emit(plan, (2,), p["uid"], (0, 0, sc.W, sc.H), lambda lay, i: (1 << 31, len(sc.els)), False)
        spans.append((first, len(sc.els)))
    if not sc.progs:
        raise DomError("cần ít nhất một <program>")
    if v3:  # a sequence: next = id | auto | stay, dur 0 = until go(); nothing is retimed (each program has its clock)
        puids = {e["id"]: e["uid"] for e in sc.els if e["kind"] == K_PROGRAM}
        for pr in sc.progs:
            nx = pr["next"]
            if nx not in ("auto", "stay") and nx not in puids:
                raise DomError(f"{pr['line']}: next='{nx}' không phải id của một <program> (hoặc auto, stay)")
            pr["next"] = NEXT_AUTO if nx == "auto" else NEXT_STAY if nx == "stay" else puids[nx]
            if pr["dur"] > 0x7FFFFFFF:
                raise DomError(f"{pr['line']}: dur quá 2^31 ms")
    elif len(sc.progs) > 1:  # they play in turn: each needs its time on screen; the board plays one cycle <= 2^31 ms
        for pr, el in ((pr, next(e for e in sc.els if e["uid"] == pr["uid"])) for pr in sc.progs):
            if not pr["dur"]:
                raise DomError(f"dòng {el['line']} <program id=\"{el['id']}\">: cần dur khi scene có nhiều program")
        if sum(pr["dur"] * max(pr["repeat"], 1) for pr in sc.progs) > 0x7FFFFFFF:
            raise DomError("tổng dur × repeat của các program quá 2^31 ms")
        retime(sc, spans)
    for e, first, end in carries:  # inner areas first: a moving loop carries the content and child areas
        moves = [an for an in e["anims"] if an[0] in (P_X, P_Y)]
        for d in sc.els[first:end] if moves else ():
            if any(x[0] == an[0] for x in d["anims"] for an in moves):
                raise DomError(f"dòng {d['line']} id '{d['id']}': hoạt ảnh dịch chuyển trong area '{e['id']}' cũng "
                               "dịch chuyển (lồng nhau chưa hỗ trợ)")
            d["anims"] += [an if an[1] & A_REL else  # relative (a track of .pdom 3): the same offset, as is
                           an[:4] + tuple(v + d["x"] - e["x"] if an[0] == P_X else v + d["y"] - e["y"] for v in an[4:6])
                           + an[6:] for an in moves]
    if scripted and len(sc.progs) > 1 and not v3:
        raise DomError(f"dòng {sc.els[0]['line']}: scene có script chỉ được một <program> (chưa hỗ trợ nhiều)")
    for pr, (first, end) in zip(sc.progs, spans) if v3 else ():  # exit_ms: the longest exit track of the program
        pr["exit"] = max([a[6] + a[7] for e in sc.els[first:end] for a in e["anims"] if a[1] & 0x30 == PH_EXIT],
                         default=0)
        if pr["exit"] > 65535:
            raise DomError(f"{pr['line']}: pha exit dài {pr['exit']} ms > 65535 ms")
    if v3:  # ADR-0141 section 1: one live source (video / stream) per program, at most MAX_BUFFERS buffers
        for pr in sc.progs:
            srcs = [e for p, e in lives if p is None or p is pr]
            if len(srcs) > 1:
                raise DomError(f"dòng {srcs[1]['line']} id '{srcs[1]['id']}': program '{pr['pid']}' đã có nguồn sống "
                               f"'{srcs[0]['id']}' (dòng {srcs[0]['line']}): mỗi program một <video> hoặc một <stream> "
                               "(card có một rt_canvas)")
        for e in sc.els:  # out: of what never leaves: v1 plays no exit phase there (say so, do not drop it silently)
            if (len(sc.progs) == 1 or e["uid"] in glob) and any(a[1] & 0x30 == PH_EXIT for a in e["anims"]):
                why = "ngoài mọi program, không rời" if e["uid"] in glob else "cảnh chỉ một program, nó hiện lại không rời"
                warn.append((e["id"], f"dòng {e['line']}: out: không phát ({why})", "warn"))
        if info and info.get("edit"):
            check_edits(sc)
    drawn = [e for e in sc.els if e["kind"] != K_PROGRAM]
    for rank, e in enumerate(sorted(drawn, key=lambda e: e["zkey"])):
        e["z"] = rank  # Studio resolves z-index + document order into one total order
    seen = {}
    for e in sc.els:
        o = seen.setdefault(e["uid"], e)
        if o is not e:
            raise DomError(f"dòng {e['line']}: id '{e['id']}' và '{o['id']}' (dòng {o['line']}) trùng mã uid, đổi một id")
        if len(e["anims"]) > MAX_ANIMS:
            raise DomError(f"dòng {e['line']} id '{e['id']}': quá {MAX_ANIMS} bước hoạt ảnh")
    if v3 and info and not info["scripts"] and not sc.bindings:
        scripted = False  # a DOM 2 scene without script and without {{ }} / bind-*: no SCRIPT section
    if scripted:  # one SCRIPT section for the whole scene: every <script>, {{ }} and bind-* (docs/07 section 8)
        mod = script_module()
        if mod is None:
            raise DomError("scene có <script> nhưng thiếu dom/script.py (encode, decode, split, reverse, VERSION)")
        try:
            table = {e["id"]: dict(kind=e["kind"], cap=e["cap"], line=e["line"]) for e in sc.els}
            if v3:  # DOM 2: scripts and bindings from normalize_v2 / layout straight to compile_scene (any number of
                # programs, canvas scripts anywhere in the scene); classes for all(".x"), natives and decls back
                cls = info["classes"]
                table = {e["id"]: dict(table[e["id"]], uid=e["uid"], classes=cls.get(e["id"], []))
                         for e in sc.els if not e["id"].startswith(GLOBAL)}
                byid = {e["id"]: e for e in sc.els}
                scripts = []
                if len(info["scripts"]) > MAX_SCRIPTS:
                    raise DomError(f"scene có {len(info['scripts'])} <script>: quá {MAX_SCRIPTS} script của board")
                sc.field_decls = set()
                fields = info["desc"]["fields"]
                if info["scripts"]:  # and scripts: the fields a binding reads that no script declares (L5)
                    mine = {m for x in info["scripts"] for m in re.findall(
                        r"\b(?:data|param|let|const|var|function)\s+([A-Za-z_]\w*)", x["src"])}
                    read = " ".join(" ".join(re.findall(r"\{\{(.*?)\}\}", b["src"])) if b["prop"] == "text" else b["src"]
                                    for b in sc.bindings)
                    fields = {n: f for n, f in fields.items() if n not in mine and
                              re.search(rf"(?<![\w.]){re.escape(n)}(?!\w)", read)}
                fs = None
                if not info["scripts"] or fields:  # the <description> fields the bindings read, as declarations
                    fsrc, sc.field_decls = fields_script(fields)
                    fs = dict(src=fsrc, line=1, where="<description> fields", owner_uid=0, canvas=None,
                              budget=None, seed=None, sheet=None, fallback=0x400000)
                for x in info["scripts"]:
                    cv = byid.get(x["canvas"]) if x["canvas"] else None
                    if x["canvas"] and (cv is None or cv["kind"] != K_CANVAS):
                        raise DomError(f"dòng {x['line']} <script for=\"{x['canvas']}\">: không có <canvas> id đó")
                    sheet = (cv["asset"][0], cv["asset"][2], cv["asset"][3], cv["param"] & 255, cv["param"] >> 8 & 255) \
                        if cv and cv["asset"] else None
                    scripts.append(dict(src=x["src"], line=x["line"], where=x["where"], owner_uid=cv["uid"] if cv else 0,
                                        canvas=x["canvas"], budget=x["budget"], seed=x["seed"], sheet=sheet,
                                        fallback=cv["color"] if cv else 0x400000))
                if fs:  # after the scene's scripts: their indexes stay
                    scripts.append(fs)
                    if len(scripts) > MAX_SCRIPTS:
                        raise DomError(f"scene có {len(scripts)} script (gồm fields của <description>): quá {MAX_SCRIPTS}")
                tracked = {(e["id"], SCRIPT_PROPS[a[0]]): f"dòng {e['line']} (track CSS)" for e in sc.els
                           for a in e["anims"] if a[0] < len(SCRIPT_PROPS) and e["id"] in table}
                scene = dict(programs=[pr["pid"] for pr in sc.progs], size=(sc.W, sc.H), kind=info["desc"]["kind"],
                             themes=[t["name"] for t in (sc.themes.get("themes") or [])], tracks=tracked)
                loader = pkg_loader(mod, base_dir, packages)
                S, E, scs = mod.compile_scene(table, scripts, sc.bindings, base_dir, packages, loader=loader,
                                              scene=scene)
                body = struct.pack("<I", len(S)) + S + struct.pack("<I", len(E)) + E
                sc.decls, sc.natives = list(scs.decls), sorted(set(scs.natives))
                sc.kept = [(scr.idx, f["name"]) for scr in scs.scripts for f in scr.funcs]  # baked functions
                sc.buffers = canvas_buffers(mod, scs)
            else:
                body = mod.encode(script_src, table)
        except mod.ScriptError as ex:
            raise DomError(str(ex)) from None
        sc.scripts = [(0, mod.VERSION, body)]
    if v3:  # ADR-0141 section 1: at most MAX_BUFFERS buffers (video, stream, canvas that draws, tiles() map); after the
        # scripts are compiled, which is what tells a canvas that needs a buffer from one that is only a box
        bufs = [e for e in sc.els for _ in range(sc.buffers.get(e["id"], 0) if e["kind"] == K_CANVAS else
                                                 e["kind"] in (K_VIDEO, K_STREAM))]
        if len(bufs) > MAX_BUFFERS:
            b = bufs[MAX_BUFFERS]
            raise DomError(f"dòng {b['line']} id '{b['id']}': cảnh có {len(bufs)} buffer (video, stream, canvas que "
                           f"vẽ buffer, tiles()) > {MAX_BUFFERS}")
    return sc


def canvas_buffers(mod, scs):
    """canvas id -> dp buffers its script takes (v2/compiler/cells.py): one when it calls clear / fill / pixel /
    pixels / fills, one more per tiles() call site. text(), sprite() and a canvas without a script need none.
    ponytail: counts every function of the script, also one draw() never reaches; the compiler has the last word."""
    own = {mod.HELPERS[n][0]: 1 for n in ("clear", "fill", "pixel", "pixels", "@pixels_c", "fills")}
    tiles, out = mod.HELPERS["tiles"][0], {}
    for scr in scs.scripts:
        if not scr.canvas:
            continue
        todo, drew, maps = [f["body"] for f in scr.funcs], 0, 0
        while todo:
            n = todo.pop()
            if n.kind == mod.N_HELPER:
                drew |= own.get(n.val, 0)
                maps += n.val == tiles
            todo += n.kids
        out[scr.canvas] = out.get(scr.canvas, 0) + drew + maps
    return out


# ------------------------------------------------------------------ packages (docs/11 section 3)


def find_package(name, packages=None):
    """Directory of package `name` (<dir>/<name>/lumix.json, first hit in CSS.package_dirs order), None if absent."""
    for d in CSS.package_dirs(packages):
        p = os.path.join(d, *name.split("/"))
        if os.path.isfile(os.path.join(p, "lumix.json")):
            return p
    return None


def package_meta(pdir):
    import json
    try:
        return json.load(open(os.path.join(pdir, "lumix.json"), encoding="utf-8"))
    except (OSError, ValueError) as ex:
        raise DomError(f"{pdir}/lumix.json: {ex}") from None


def package_hash(pdir):
    """sha256 of a package (docs/11 3.3): over its files except README.md, sorted by path relative to the package,
    one line each: '<path>' NUL '<sha256 hex of the file>' LF (path with '/'), UTF-8."""
    import hashlib
    rows = []
    for d, dirs, files in os.walk(pdir):
        dirs.sort()
        for f in files:
            full = os.path.join(d, f)
            rel = os.path.relpath(full, pdir).replace(os.sep, "/")
            if rel == "README.md" or "__pycache__" in rel:
                continue
            rows.append((rel, hashlib.sha256(open(full, "rb").read()).hexdigest()))
    return hashlib.sha256("".join(f"{r}\0{h}\n" for r, h in sorted(rows)).encode()).hexdigest()


def pkg_loader(mod, base_dir, packages):
    """script.py's fs_loader: package names (every <kind>/<name>: lumix/, lab/, fx/, bg/, border/, typo/, clock/ …)
    resolve to <dir>/<name>/ with lumix.json "script", and a relative import ("./x.djs", "../x.djs") inside a package
    resolves inside that package (fs_loader keeps each package's directory as the root its files may not leave)."""
    return mod.fs_loader(base_dir, packages)


MAX_SCRIPTS = 16  # RTS_MAX_SCRIPTS of the board


class MissingPackages(DomError):
    """A bake needs packages or native effects that are not there: exit code 3. pkgs: [(name, version or None)]
    (packages) or [(name, version, type)] with type "package" | "deff" (a pinned effect the catalog does not have)."""
    def __init__(self, pkgs):
        self.packages = [tuple(p) if len(p) == 3 else (p[0], p[1], "package") for p in pkgs]
        super().__init__("thiếu gói: " + ", ".join(("hiệu ứng " if t == "deff" else "") + (f"{n}@{v}" if v else n)
                                                   for n, v, t in self.packages))


class PackageHashError(DomError):
    """An installed package (or a catalog effect) differs from its pin in <description> packages:.
    rows: [(name, version, pinned, actual)] or [(name, version, pinned, actual, type)]."""
    def __init__(self, rows):
        self.rows = [tuple(r) if len(r) == 5 else tuple(r) + ("package",) for r in rows]
        super().__init__("; ".join(f"{'hiệu ứng' if t == 'deff' else 'gói'} {n}@{v}: sha256 {a[:12]}… khác bản ghim "
                                   f"{p[:12]}… (chạy --lock nếu cố ý đổi)" for n, v, p, a, t in self.rows))


def installed_packages(packages=None):
    """Every package under the package dirs (first hit of a name wins, as for a bake): [dict(name, version, dir,
    register (lumix.json "register" as written, or None: the baker no longer reads it), description)] by name."""
    out = {}
    for d in CSS.package_dirs(packages):
        for scope in sorted(os.listdir(d)) if os.path.isdir(d) else ():
            sd = os.path.join(d, scope)
            for nm in sorted(os.listdir(sd)) if os.path.isdir(sd) else ():
                name = f"{scope}/{nm}"
                pdir = os.path.join(sd, nm)
                if name in out or not os.path.isfile(os.path.join(pdir, "lumix.json")):
                    continue
                try:
                    meta = package_meta(pdir)
                except DomError as ex:
                    out[name] = dict(name=name, version=None, dir=pdir, register=None, error=str(ex))
                    continue
                out[name] = dict(name=name, version=meta.get("version"), dir=pdir, register=meta.get("register"),
                                 description=meta.get("description", ""))
    return [out[k] for k in sorted(out)]


def css_package(name, packages=None):
    """Does <use package=name> feed CSS (an index.dcss / "entry")? Missing packages count as CSS (css.py reports
    them); script-only packages do not become @use."""
    pdir = find_package(name, packages)
    return pdir is None or os.path.isfile(os.path.join(pdir, package_meta(pdir).get("entry", "index.dcss")))


# ------------------------------------------------------------------ native effects (.deff, docs/11)
# The compiler never runs nor embeds an effect: it checks the name, version and layer against a catalog and writes
# a reference the card resolves in its SD library (element kind 11, asset kind 3, section DEFFS).
#
# Catalog (--deff-catalog FILE; default: deff/build/catalog.json of this repo, written by `sh deff/build.sh`):
# {"abi": 1, "effects": [{"name": "effect/snow", "version": "1.0.0", "kind": "effect", "layer": "over",
# "flags": ["OPAQUE"|"ADD"], "update_hz", "state_size", "state_per_px", "n_inputs", "input_kind": ["MASK8"|"RGB"],
# "content_id": "<64 hex: sha256 of the normalised source>", "sizes": {…}, "host_us": {…}}, …]} (or a bare list);
# layer is under | over | filter; kind is the part of the name before '/'; see load_catalog.

DEFF_KINDS = ("effect", "background", "border", "text")  # deff_kind 1..4 of runtime/include/deff.h
DEFF_LAYERS = {"under": 1, "over": 2, "filter": 3}  # deff_layer of deff.h
DEFF_FLAGS = {"opaque": 1, "add": 2}  # deff_flags of deff.h (DEFF_F_OPAQUE, DEFF_F_ADD)
DEFF_INPUTS = {"mask8": 1, "rgb": 2}  # deff_input of deff.h; asset kind A_MASK8 / 0 (planar RGB image)
ASSET_REF = re.compile(r"asset:[\x21-\x7e]{1,57}")  # an asset name as <img src> writes it
DEFF_NAME = re.compile(r"(effect|background|border|text)/[a-z0-9][a-z0-9-]*")  # at most 39 bytes (deff_info.name)
DEFF_REF = re.compile(r"((?:effect|background|border|text)/[a-z0-9][a-z0-9-]*)@([0-9]+\.[0-9]+\.[0-9]+)")
SEMVER = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+")
FX_SHORT = (("fx-background", "background", "under"), ("effect", "effect", "over"), ("fx-border", "border", "over"))
DEFF_REC = 44  # DEFFS record: name_hash u32, content_id 32 B, state_size u32, layer u8, flags u8, reserved u16
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FX_DECL = re.compile(r"(?<![\w-])(effect|fx-background|fx-border)\s*:\s*([^;{}\"]*)")


def ver_key(v):
    return tuple(int(x) for x in v.split("."))


DEFAULT_CATALOG = os.path.join(REPO, "deff", "build", "catalog.json")  # written by `sh deff/build.sh`


def find_catalog(path=None, packages=None):
    """The catalog file a bake uses: `path` (--deff-catalog), else deff/build/catalog.json of this repo (made by
    `sh deff/build.sh`), else the first catalog.json in the package dirs (a copy shipped beside packages); None when
    there is none."""
    if path:
        return path
    if os.path.isfile(DEFAULT_CATALOG):
        return DEFAULT_CATALOG
    for d in CSS.package_dirs(packages):
        f = os.path.join(d, "catalog.json")
        if os.path.isfile(f):
            return f
    return None


_CATALOGS = {}


def load_catalog(path):
    """catalog.json -> {name: {version: entry}}, entry = dict(name, version, kind, layer (1..3), state_size,
    content_id (hex), flags, state_per_px, update_hz, input_kind [1 mask8 | 2 rgb per input]); every entry checked.
    The file is deff/build/catalog.json's form {"abi": 1, "effects": [entry, …]} or a bare list of entries.
    flags (deff_flags: 1 opaque, 2 add; or a list of names, any case: ["OPAQUE"]), state_per_px (0..64, what the
    loader takes), update_hz, n_inputs and input_kind (numbers 1|2 or "MASK8"|"RGB", any case) may be left out:
    0 / none. state_size: DEFFS gets the largest state size of any build (the runtime accepts a module declaring
    <= it; pointers make .so 64-bit, wasm32 and Xtensa differ): the max of "state_size" and the optional per-build
    "state_sizes" {build: bytes} (or "state_size" written as that mapping). deff/build/catalog.json carries only the
    host .so value (x86_64, the largest in practice), which is then used as is. Other keys (sizes = file bytes per
    build, host_us, …) are not read."""
    import hashlib
    import json
    key = os.path.abspath(path)
    try:
        data = open(key, "rb").read()
    except OSError as ex:
        raise DomError(f"danh mục hiệu ứng {path}: {ex}") from None
    h = hashlib.sha256(data).hexdigest()  # the cache: by path and content (a rewrite in the same FS tick is seen)
    if _CATALOGS.get(key, (None,))[0] == h:
        return _CATALOGS[key][1]
    try:
        raw = json.loads(data.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n"))
    except ValueError as ex:
        raise DomError(f"danh mục hiệu ứng {path}: {ex}") from None
    if isinstance(raw, dict):  # deff/build/catalog.json: {"abi": 1, "effects": [...]}
        if raw.get("abi", 1) != 1 or not isinstance(raw.get("effects"), list):
            raise DomError(f"danh mục hiệu ứng {path}: cần {{\"abi\": 1, \"effects\": [...]}} (ABI v1)")
        raw = raw["effects"]
    if not isinstance(raw, list):
        raise DomError(f"danh mục hiệu ứng {path}: cần một danh sách JSON (hoặc {{abi, effects}})")
    out = {}
    for i, x in enumerate(raw):
        w = f"danh mục hiệu ứng {path} mục {i}"
        if not isinstance(x, dict):
            raise DomError(f"{w}: cần một ánh xạ")
        name, ver, lay = x.get("name"), x.get("version"), x.get("layer")
        if not (isinstance(name, str) and DEFF_NAME.fullmatch(name) and len(name) <= 39):
            raise DomError(f"{w}: name '{name}' phải loại/tên ({'|'.join(DEFF_KINDS)}/[a-z0-9-]…, tối đa 39 byte)")
        w = f"danh mục hiệu ứng {path}: {name}"
        if not (isinstance(ver, str) and SEMVER.fullmatch(ver) and len(ver) <= 15):
            raise DomError(f"{w}: version X.Y.Z (tối đa 15 byte)")
        if x.get("kind") != name.split("/")[0]:
            raise DomError(f"{w}@{ver}: kind '{x.get('kind')}' khác phần đầu của tên")
        lay = DEFF_LAYERS.get(lay, lay if type(lay) is int and lay in (1, 2, 3) else None) if isinstance(lay, (str, int)) \
            else None  # a number must be an int (2.0 is refused, as for flags / state_size)
        if lay is None:
            raise DomError(f"{w}@{ver}: layer under|over|filter")
        ss = x.get("state_size")
        sb = x.get("state_sizes", {})  # per build ({"x86_64.so": 64, "wasm32.wasm": 48, "xtensa": 40}), optional
        if isinstance(ss, dict):  # the same thing written as "state_size": {build: bytes}
            ss, sb = None, ss
        if not isinstance(sb, dict) or (ss is None and not sb):
            raise DomError(f"{w}@{ver}: state_size là số byte >= 0 (hoặc state_sizes {{bản build: số byte}})")
        sizes = ([ss] if ss is not None else []) + list(sb.values())
        if not all(isinstance(v, int) and not isinstance(v, bool) and 0 <= v <= 0x7FFFFFFF for v in sizes):
            raise DomError(f"{w}@{ver}: state_size là số byte >= 0")
        ss = max(sizes)  # DEFFS state_size: the largest of any build (a module may declare less, docs/11 4)
        cid = x.get("content_id")
        if not (isinstance(cid, str) and re.fullmatch(r"[0-9a-f]{64}", cid)):
            raise DomError(f"{w}@{ver}: content_id 64 hex (sha256)")
        fl = x.get("flags", 0)
        if isinstance(fl, list):  # ["opaque", "add"] or the deff_flags number
            fl = [f.lower() if isinstance(f, str) else f for f in fl]
            if not all(f in DEFF_FLAGS for f in fl):
                raise DomError(f"{w}@{ver}: flags {'|'.join(DEFF_FLAGS)}")
            fl = sum(DEFF_FLAGS[f] for f in set(fl))
        spp, hz, ni, ik = x.get("state_per_px", 0), x.get("update_hz", 0), x.get("n_inputs", 0), x.get("input_kind", [])
        ik = [DEFF_INPUTS.get(k.lower() if isinstance(k, str) else k, k) for k in ik] if isinstance(ik, list) else ik
        for k, v, hi in (("flags", fl, 2), ("state_per_px", spp, 64), ("update_hz", hz, 255), ("n_inputs", ni, 2)):
            if not (isinstance(v, int) and not isinstance(v, bool) and 0 <= v <= hi):
                raise DomError(f"{w}@{ver}: {k} 0..{hi}")
        if not (isinstance(ik, list) and len(ik) == ni and all(k in (1, 2) and not isinstance(k, bool) for k in ik)):
            raise DomError(f"{w}@{ver}: input_kind: n_inputs mục, mỗi mục 1 (mask8) hoặc 2 (rgb)")
        if ver in out.get(name, {}):
            raise DomError(f"{w}@{ver}: hai lần trong danh mục")
        out.setdefault(name, {})[ver] = dict(name=name, version=ver, kind=x["kind"], layer=lay, state_size=ss,
                                             content_id=cid, flags=fl, state_per_px=spp, update_hz=hz,
                                             input_kind=ik)
    _CATALOGS[key] = (h, out)
    return out


def deff_entry(cat, cat_path, name, version, w):
    """The catalog entry of name@version; errors name the closest effects or the versions there are."""
    import difflib
    if cat is None:
        raise DomError(f"{w}: hiệu ứng {name}: không có danh mục hiệu ứng: chạy `sh deff/build.sh` (ghi "
                       "deff/build/catalog.json), hoặc --deff-catalog FILE")
    if name not in cat:
        near = difflib.get_close_matches(name, sorted(cat), n=3, cutoff=0.5)
        raise DomError(f"{w}: hiệu ứng '{name}' không có trong danh mục {cat_path}" +
                       (f" (gần nhất: {', '.join(near)})" if near else ""))
    if version not in cat[name]:
        raise DomError(f"{w}: {name}@{version} không có trong danh mục (có: "
                       f"{', '.join(sorted(cat[name], key=ver_key))})")
    return cat[name][version]


def deff_refs(src):
    """Native effects a DOM 2 text names, read without laying it out (for --deps, --lock, the pin check):
    [(full name, version written or None, via)]. <deff src="…"> in <scene>, and the CSS shorthands effect /
    fx-background / fx-border in <style> and style="" (a call written through var() is not seen here; the bake
    still checks it)."""
    root, out = parse(src), []

    def css(text, line, what):
        for m in FX_DECL.finditer(text):
            kind = {p: k for p, k, _ in FX_SHORT}[m.group(1)]
            depth, item, items = 0, "", []
            for ch in m.group(2):
                depth += {"(": 1, ")": -1}.get(ch, 0)
                if ch == "," and depth == 0:
                    items.append(item)
                    item = ""
                else:
                    item += ch
            items.append(item)
            for it in (x.strip() for x in items):
                mm = re.match(r"([a-z][a-z0-9/-]*)(?:@([0-9]+\.[0-9]+\.[0-9]+))?", it)
                if not mm or mm.group(1) in ("none", "var", "calc"):
                    continue
                nm = mm.group(1) if "/" in mm.group(1) else f"{kind}/{mm.group(1)}"
                ln = line + text[:m.start()].count("\n")
                out.append((nm, mm.group(2), f"{m.group(1)}: dòng {ln}{what}"))
    for n in root.kids:
        if n.tag == "style":
            css(n.text, n.line, " (<style>)")
        elif n.tag == "scene":
            for k in [n] + list(walk(n)):
                if k.tag == "deff":
                    mr = DEFF_REF.fullmatch(k.attrs.get("src", ""))
                    if mr:
                        out.append((mr.group(1), mr.group(2), f"<deff> dòng {k.line}"))
                if "style" in k.attrs:
                    css(k.attrs["style"], k.line, "")
    return out


def deff_deps(src, catalog=None, packages=None):
    """deps() rows of the native effects of a DOM 2 text: dict(type "deff", name, version (wanted: written, else the
    pinned one, else None = any), found, installed (the catalog version a bake / --lock takes, None if absent),
    sha256 (its content_id), pinned (sha256 of the pin when it pins that version), via, dir (catalog file))."""
    refs = deff_refs(src)
    if not refs:
        return []
    pins = _file_roots(src)[0]
    path = find_catalog(catalog, packages)
    cat = load_catalog(path) if path else None
    rows, seen = [], {}
    for name, ver, via in refs:
        pin = pins.get(name) if isinstance(pins.get(name), dict) else None
        ver = ver or (pin or {}).get("version")
        if (name, ver) in seen:
            continue
        have = (cat or {}).get(name, {})
        inst = ver if ver in have else None if ver else max(have, key=ver_key, default=None)
        e = dict(type="deff", name=name, version=ver, found=inst is not None, installed=inst,
                 sha256=have[inst]["content_id"] if inst else None,
                 pinned=pin.get("sha256") if pin and pin.get("version") == (ver or inst) else None,
                 via=via, dir=path)
        seen[(name, ver)] = e
        rows.append(e)
    return rows

# ------------------------------------------------------------------ dependencies, pins (docs/11 3.3), --deps, --lock

IMPORT_RE = re.compile(r"""\bfrom\s+["']([^"'./][^"']*)["']""")
CSS_USE_RE = re.compile(r"""@use\s+["']([^"'@]+)(?:@([0-9]+\.[0-9]+\.[0-9]+))?["']""")


def _file_roots(src):
    """DOM 2 text -> (pins {name: {version, sha256}}, roots [(name, version | None, why)], css_used bool)."""
    root = parse(src)
    pins, roots, css = {}, [], False
    for n in root.kids:
        if n.tag == "description":
            try:
                d = yaml_subset(src[n.inner:n.inner_end], n.line)
            except DomError:  # the bake reports it (normalize_v2); here: no pins
                d = None
            pk = (d.get("packages") if isinstance(d, dict) else None) or {}
            if not isinstance(pk, dict):  # a list, a string, a number: a line error, not a traceback
                raise DomError(f"{where(n)}: packages: ánh xạ tên: {{version, sha256}}")
            pins = dict(pk)
        elif n.tag == "style":
            for m in CSS_USE_RE.finditer(n.text):
                roots.append((m.group(1), m.group(2), "@use"))
                css = True
        elif n.tag == "script":
            roots += [(m, None, "import") for m in IMPORT_RE.findall(n.text)]
        elif n.tag == "scene":
            for k in walk(n):
                if k.tag == "use":
                    mu = re.fullmatch(r"(.+)@([0-9]+\.[0-9]+\.[0-9]+)", k.attrs.get("package", ""))
                    if mu:
                        roots.append((mu.group(1), mu.group(2), "use"))
                elif k.tag == "script":
                    roots += [(m, None, "import") for m in IMPORT_RE.findall(k.text)]
    return pins, [r for r in roots if not r[0].startswith("sys/")], css


def deps(src, packages=None, deff_catalog=None):
    """Every package a DOM 2 file needs, transitively (<use>, @use, script imports, lumix.json requires, a
    package's own @use and imports; lumix/base when no CSS package is used): [dict(type "package", name, version
    (wanted, None = any), found, installed (version or None), sha256 (of the installed copy, None if missing), pinned
    (sha256 in <description> or None), dir, via)] in discovery order; then its native effects (deff_deps: type
    "deff", resolved against the catalog)."""
    if isinstance(src, bytes):
        src = src.decode("utf-8")
    pins, todo, css = _file_roots(src)
    out, seen = [], {}
    while todo:
        name, ver, why = todo.pop(0)
        if name in seen:
            e = seen[name]
            if ver and e["version"] is None:
                e["version"] = ver
                e["found"] = e["installed"] == ver
            continue
        pdir = find_package(name, packages)
        meta = package_meta(pdir) if pdir else {}
        e = dict(type="package", name=name, version=ver, found=bool(pdir) and (ver is None or meta.get("version") == ver),
                 installed=meta.get("version"), sha256=package_hash(pdir) if pdir else None,
                 pinned=(pins.get(name) or {}).get("sha256") if isinstance(pins.get(name), dict) else None,
                 dir=pdir, via=why)
        seen[name] = e
        out.append(e)
        if not pdir:
            continue
        entry = os.path.join(pdir, meta.get("entry", "index.dcss"))
        if os.path.isfile(entry):
            css = True
            todo += [(m.group(1), m.group(2), f"@use trong {name}") for m in CSS_USE_RE.finditer(open(
                entry, encoding="utf-8").read())]
        req = meta.get("requires", {})
        todo += [(rn, rv, f"requires của {name}") for rn, rv in (req.items() if isinstance(req, dict) else ())]
        for d, dirs, files in os.walk(pdir):
            dirs.sort()  # a fixed order whatever the file system's (readdir order)
            for f in sorted(files):
                if f.endswith(".djs"):
                    todo += [(m, None, f"import trong {name}") for m in IMPORT_RE.findall(
                        open(os.path.join(d, f), encoding="utf-8").read()) if not m.startswith("sys/")]
    if not css and "lumix/base" not in seen:  # css.py IMPLICIT_USE: a scene without a CSS package gets lumix/base
        pdir = find_package("lumix/base", packages)
        out.append(dict(type="package", name="lumix/base", version=None, found=bool(pdir),
                        installed=package_meta(pdir).get("version")
                        if pdir else None, sha256=package_hash(pdir) if pdir else None,
                        pinned=(pins.get("lumix/base") or {}).get("sha256") if isinstance(pins.get("lumix/base"), dict)
                        else None, dir=pdir, via="mặc định (scene không có gói CSS)"))
    fx = deff_deps(src, deff_catalog, packages)
    both = sorted({d["name"] for d in out} & {d["name"] for d in fx})
    if both:  # one packages: key cannot pin two things
        raise DomError(f"'{both[0]}' vừa là gói (<use>, import) vừa là hiệu ứng native: đổi một tên")
    return out + fx


def check_packages(src, packages=None, deff_catalog=None):
    """Before a .pdom 3 bake: every needed package installed and every pinned native effect in the catalog (else
    MissingPackages), each equal to its pin (else PackageHashError). An effect that is not pinned is checked by
    layout() (the line, the closest names, the versions there are). Returns deps()."""
    ds = deps(src, packages, deff_catalog)
    pins = {k: v for k, v in _file_roots(src)[0].items() if isinstance(v, dict)}
    miss = [(d["name"], d["version"], d["type"]) for d in ds if not d["found"] and (
        d["type"] == "package" or d["name"] in pins and pins[d["name"]].get("version") == d["version"])]
    if miss:
        raise MissingPackages(miss)
    bad = [(d["name"], d["installed"], d["pinned"], d["sha256"], d["type"]) for d in ds
           if d["pinned"] and d["found"] and d["pinned"] != d["sha256"]]
    if bad:
        raise PackageHashError(bad)
    return ds


def lock(src, packages=None, deff_catalog=None):
    """DOM 2 text -> the same text with the packages: block of <description> written from deps() (every needed
    package, transitively, at its installed version and sha256; every native effect at its wanted version, else the
    catalog's newest, and its content_id). Other lines of <description> are kept."""
    if isinstance(src, bytes):
        src = src.decode("utf-8")
    ds = deps(src, packages, deff_catalog)
    miss = [(d["name"], d["version"], d["type"]) for d in ds if not d["found"]]
    if miss:
        raise MissingPackages(miss)
    dn = next((n for n in parse(src).kids if n.tag == "description"), None)
    if dn is None:
        raise DomError("thiếu <description>")
    out, skip = [], False
    for ln in src[dn.inner:dn.inner_end].split("\n"):
        if re.match(r"packages\s*:", ln):  # the old block: this line and the indented lines under it
            skip = True
            continue
        if skip and ln.strip() and ln[0] in " \t":
            continue
        skip = False
        out.append(ln)
    while len(out) > 1 and not out[-1].strip():
        out.pop()
    block = ["packages:"] + [f"  {d['name']}: {{version: {d['installed']}, sha256: {d['sha256']}}}" for d in ds]
    new = "\n".join(out + block) + "\n"
    return src[:dn.inner] + new + src[dn.inner_end:]


# ------------------------------------------------------------------ DOM Script 2 file form (.pdom 3 only)
# docs: lumix.DOMScript/docs/10_dom_script_2.md sections 2-3. The four blocks are turned into the 1.x tree shape the
# rest of this file (and css.py, script.py) reads, keeping every line where it was, so errors keep their line.

REMOVED_TAGS = {
    "component": "dùng gói (<use>) hoặc @utility", "slot": "dùng gói (<use>) hoặc @utility",
    "data": "khai `data tên: kiểu` trong <script>, hoặc fields: trong <description>",
    "screen": "file DOM 2: <description> <style> <scene size=\"WxH\"> <script>",
    "head": "file DOM 2: <description> <style> <scene size=\"WxH\"> <script>",
    "meta": "cỡ tấm: <scene size=\"WxH\">; meta khác: <description>",
    "title": "tên mẫu: template.id trong <description>",
    "template": "phần tử nằm thẳng trong <program> (class/style của nó đặt trên <program>)",
    "border": "CSS border (vd class=\"border border-line\")", "ads": "chưa có ở DOM 2"}
REMOVED_ATTRS = {"datastream": "khai `data tên` trong <script> rồi viết {{ tên }}",
                 "in": "class in:hiệu_ứng (CSS)", "out": "class out:hiệu_ứng (CSS)"}
EDIT_ITEMS = ("text", "color", "src", "hidden", "value", "to")
YAML_BAD = re.compile(r"^\s*[&*!|>%@`]")


class Desc(dict):
    """<description> as read (only the checked keys are used)."""


def _yaml_scalar(v, w):
    v = v.strip()
    if not v:
        return None
    if YAML_BAD.match(v):
        raise DomError(f"{w}: '{v[:20]}': YAML tập con không có neo, thẻ kiểu, chuỗi nhiều dòng")
    if v[0] in "\"'":
        q = v[0]
        if len(v) < 2 or v[-1] != q:
            raise DomError(f"{w}: chuỗi '{v[:20]}' chưa đóng")
        body = v[1:-1]
        return body.replace('\\"', '"').replace("\\\\", "\\") if q == '"' else body.replace("''", "'")
    if v[0] == "{" or v[0] == "[":
        return _yaml_flow(v, w)
    if v in ("true", "false"):
        return v == "true"
    if v in ("null", "~"):
        return None
    if re.fullmatch(r"-?[0-9]+", v):
        return int(v)
    if re.fullmatch(r"-?[0-9]+\.[0-9]+", v):
        return float(v)
    return v


def _yaml_split(s, w):
    """'a, {b: 1, c: [2, 3]}, "x, y"' -> top-level comma pieces."""
    out, depth, cur, q = [], 0, "", None
    for ch in s:
        if q:
            cur += ch
            q = None if ch == q else q
            continue
        if ch in "\"'":
            q = ch
        elif ch in "{[":
            depth += 1
        elif ch in "}]":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
            continue
        cur += ch
    if q or depth:
        raise DomError(f"{w}: '{s[:30]}' chưa đóng")
    return out + ([cur] if cur.strip() else [])


def _yaml_flow(v, w):
    if v[-1] != {"{": "}", "[": "]"}[v[0]]:
        raise DomError(f"{w}: '{v[:30]}' chưa đóng")
    parts = _yaml_split(v[1:-1], w)
    if v[0] == "[":
        return [_yaml_scalar(p, w) for p in parts]
    out = {}
    for p in parts:
        k, sep, val = p.partition(":")
        if not sep or not k.strip():
            raise DomError(f"{w}: '{p.strip()[:30]}' cần 'khoá: giá trị'")
        out[_yaml_key(k, w, out)] = _yaml_scalar(val, w)
    return out


def _yaml_key(k, w, seen):
    k = k.strip()
    if k[:1] in "\"'":
        k = _yaml_scalar(k, w)
    if not isinstance(k, str) or not re.fullmatch(r"[A-Za-z0-9_./\-]+", k):
        raise DomError(f"{w}: khoá '{k}' sai")
    if k in seen:
        raise DomError(f"{w}: khoá '{k}' lặp")
    return k


def _uncomment(s):
    q = None
    for i, ch in enumerate(s):
        if q:
            q = None if ch == q else q
        elif ch in "\"'":
            q = ch
        elif ch == "#" and (i == 0 or s[i - 1] in " \t"):
            return s[:i]
    return s


def yaml_subset(text, line0):
    """Strict YAML subset (docs/10_dom_script_2 2.1): block maps and lists by indentation (spaces), flow {…} […],
    plain / quoted scalars, numbers, true/false, null, # comments. No anchors, tags, multi-line scalars, tabs."""
    lines = []
    for i, raw in enumerate(text.split("\n")):
        w = f"dòng {line0 + i} <description>"
        if "\t" in raw[:len(raw) - len(raw.lstrip())]:
            raise DomError(f"{w}: thụt lề bằng tab")
        s = _uncomment(raw).rstrip()
        if s.strip():
            lines.append((len(s) - len(s.lstrip(" ")), s.strip(), w))
    pos = [0]

    def block(ind):
        first = lines[pos[0]]
        if first[1].startswith("- ") or first[1] == "-":
            out = []
            while pos[0] < len(lines) and lines[pos[0]][0] == ind and (lines[pos[0]][1][:2] == "- " or
                                                                       lines[pos[0]][1] == "-"):
                _, s, w = lines[pos[0]]
                pos[0] += 1
                rest = s[1:].strip()
                if rest and not re.match(r"[A-Za-z0-9_./\-\"']+\s*:(\s|$)", rest):
                    out.append(_yaml_scalar(rest, w))
                elif rest:
                    raise DomError(f"{w}: '- khoá: …' trong danh sách: viết {{khoá: …}}")
                elif pos[0] < len(lines) and lines[pos[0]][0] > ind:
                    out.append(block(lines[pos[0]][0]))
                else:
                    out.append(None)
            return out
        out = {}
        while pos[0] < len(lines) and lines[pos[0]][0] == ind:
            _, s, w = lines[pos[0]]
            m = re.match(r"(\"[^\"]*\"|'[^']*'|[A-Za-z0-9_./\-]+)\s*:(\s+(.*))?$", s)
            if not m:
                raise DomError(f"{w}: '{s[:30]}' cần 'khoá: giá trị'")
            key = _yaml_key(m.group(1), w, out)
            pos[0] += 1
            if m.group(3) and m.group(3).strip():
                out[key] = _yaml_scalar(m.group(3), w)
            elif pos[0] < len(lines) and lines[pos[0]][0] > ind:
                out[key] = block(lines[pos[0]][0])
            else:
                out[key] = None
        return out

    if not lines:
        return {}
    v = block(lines[0][0])
    if pos[0] != len(lines):
        raise DomError(f"{lines[pos[0]][2]}: thụt lề sai")
    return v


FIELD_TYPES = ("int", "fix", "bool", "color", "time", "str", "enum")


def check_description(d, w):
    """Hard core of <description> (docs/10_dom_script_2 2.1); returns Desc with template.*, frames, license,
    fields, packages, kind. template.lang is written 2.0 (YAML float, so 2.00 too) or "2.0" (string); 2, "2" and other
    values are refused. Other keys are free text for Studio and the AI: ignored."""
    if not isinstance(d, dict):
        raise DomError(f"{w}: <description> phải là một ánh xạ YAML")
    t = d.get("template")
    if not isinstance(t, dict):
        raise DomError(f"{w}: thiếu template: (id, version, lang, target)")
    out = Desc()
    tid = t.get("id")
    if not isinstance(tid, str) or not re.fullmatch(r"[a-z0-9-]{3,48}", tid):
        raise DomError(f"{w}: template.id phải [a-z0-9-]{{3,48}}")
    ver = t.get("version")
    if not isinstance(ver, str) or not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", ver):
        raise DomError(f"{w}: template.version phải X.Y.Z")
    lang = t.get("lang")
    if not (lang == "2.0" or (type(lang) is float and lang == 2.0)):  # written 2.0 or "2.0"; not 2, "2", true
        raise DomError(f"{w}: template.lang '{lang}': compiler này đọc 2.0")
    target = t.get("target", "led")
    if target not in ("led", "tv"):
        raise DomError(f"{w}: template.target led|tv")
    fr = d.get("frames")
    if not isinstance(fr, list) or not fr or not all(isinstance(x, str) and re.fullmatch(r"K[1-7]", x) for x in fr):
        raise DomError(f"{w}: frames: danh sách K1..K7")
    lic = d.get("license")
    if not isinstance(lic, str) or not lic:
        raise DomError(f"{w}: thiếu license")
    kind = d.get("kind", "sign")
    if kind not in ("sign", "interactive", "game"):
        raise DomError(f"{w}: kind sign|interactive|game")
    pk = d.get("packages", {}) or {}
    if not isinstance(pk, dict):
        raise DomError(f"{w}: packages: ánh xạ tên: {{version, sha256}}")
    for name, v in pk.items():
        if not (isinstance(v, dict) and isinstance(v.get("version"), str) and
                re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", v["version"]) and
                isinstance(v.get("sha256"), str) and re.fullmatch(r"[0-9a-f]{64}", v["sha256"])):
            raise DomError(f"{w}: packages.{name}: cần {{version: X.Y.Z, sha256: 64 hex}}")
    fields = d.get("fields", {}) or {}
    if not isinstance(fields, dict):
        raise DomError(f"{w}: fields: ánh xạ tên: {{type, default, …}}")
    for name, f in fields.items():
        fw = f"{w}: fields.{name}"
        if not re.fullmatch(r"[a-z][a-z0-9_]*", name) or not isinstance(f, dict):
            raise DomError(f"{fw}: tên [a-z][a-z0-9_]* và {{type, default, …}}")
        unknown = set(f) - {"type", "default", "label", "param", "max", "min", "members", "lock", "stale"}
        if unknown:
            raise DomError(f"{fw}: khoá '{sorted(unknown)[0]}' không có")
        if f.get("type") not in FIELD_TYPES:
            raise DomError(f"{fw}: type {'|'.join(FIELD_TYPES)}")
    out.update(id=tid, version=ver, lang="2.0", target=target, frames=fr, license=lic, kind=kind, packages=pk,
               fields=fields)
    return out


def fields_script(fields):
    """<description> fields -> (DOM Script 2 declarations, their names), for a scene whose {{ }} / bind-* read them
    without a <script> (docs/10_dom_script_2 5.2): `param` when param: true (type, default, `in min..max` for int /
    fix / time, lock(role)), else `data` (int, fix, bool, str only; stale in ms). The PARAMS rows then come from the
    script's declarations (with their script slots), not from the fields loop of param_rows."""
    out = []
    for name, f in fields.items():
        w, t, par = f"<description> fields.{name}", f["type"], bool(f.get("param"))
        if not par and (t not in ("int", "fix", "bool", "str") or "min" in f or ("max" in f and t != "str") or
                        f.get("lock") is not None):
            raise DomError(f"{w}: dữ liệu sống (không param) đọc bằng {{{{ }}}}: chỉ int, fix, bool, str; không min, "
                           "max (trừ str), lock")
        mem = f.get("members")
        if t == "enum" and not (isinstance(mem, list) and mem and all(isinstance(x, str) for x in mem)):
            raise DomError(f"{w}: enum cần members: [a, b]")
        ty = f"str({f.get('max', 32)})" if t == "str" else f"enum({', '.join(mem)})" if t == "enum" else t
        dv = f.get("default", {"int": 0, "fix": 0, "bool": False, "color": "#000000", "time": 0, "str": "",
                               "enum": mem[0] if t == "enum" else None}[t])

        def lit(v):
            if isinstance(v, bool):
                return "true" if v else "false"
            if t == "str":
                return '"' + str(v).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'
            if t == "time" and isinstance(v, int):
                return f"{v}ms"
            return str(v)
        line = f"{'param' if par else 'data'} {name}: {ty} = {lit(dv)}"
        if par and t in ("int", "fix", "time") and ("min" in f or "max" in f):
            line += f" in {lit(f.get('min', -(1 << 31)))}..{lit(f.get('max', (1 << 31) - 1))}"
        if par and f.get("lock") is not None:
            line += f" lock({f['lock']})"
        if not par and f.get("stale"):
            line += f" stale {f['stale']}ms"
        out.append(line + ";")
    return "\n".join(out) + "\n", set(fields)


def _blank(s):
    return re.sub(r"[^\n]", " ", s)


def _tag(name, attrs, orig, void=False):
    """A start tag rebuilt with the same number of line breaks as orig (so every later line stays put)."""
    a = "".join(f' {k}="{escape(v, quote=True)}"' if v != "" or k in ("value",) else f" {k}"
                for k, v in attrs.items())
    return f"<{name}{a}" + "\n" * orig.count("\n") + (" />" if void else ">")


def normalize_v2(src, packages=None):
    """DOM 2 file (four blocks) -> (1.x-shaped text with the same lines, info). info: desc (Desc), size (W, H),
    uses [(name, version)], edit {id: [(item, line)]}, implicit (the scene had no <program>), scripts [{src, line,
    where, canvas, budget, seed}] (taken out of the text: compiled by layout() through script.compile_scene),
    classes {id: [class names as written]} (script all(".x"))."""
    root = parse(src)
    if root.text.strip():
        raise DomError(f"chữ '{root.text.strip()[:24]}' ngoài các khối")
    order = ("description", "style", "scene", "script")
    top, last = {}, -1
    for n in root.kids:
        if n.tag in REMOVED_TAGS:
            raise DomError(f"{where(n)}: <{n.tag}> đã bỏ ở DOM 2: {REMOVED_TAGS[n.tag]}")
        if n.tag not in order:
            raise DomError(f"{where(n)}: khối ngoài cùng chỉ có <description> <style> <scene> <script>")
        if n.tag in top or order.index(n.tag) < last:
            raise DomError(f"{where(n)}: mỗi khối một lần, theo thứ tự description, style, scene, script")
        top[n.tag], last = n, order.index(n.tag)
    if "scene" not in top:
        raise DomError("thiếu <scene size=\"WxH\">")
    if "description" not in top:
        raise DomError("thiếu <description> (template.id, version, lang, target; frames; license)")
    dn = top["description"]
    if dn.kids:
        raise DomError(f"{where(dn.kids[0])}: <description> là YAML, không có thẻ")
    desc = check_description(yaml_subset(src[dn.inner:dn.inner_end], dn.line), where(dn))
    sc = top["scene"]
    allow(sc, ("size", "class", "style", "transition"))  # transition: read by v2/compiler/dom2pdp.py (scene_tr)
    m = re.fullmatch(r"([0-9]{1,4})x([0-9]{1,4})", sc.attrs.get("size", ""))
    if not m or not (1 <= int(m.group(1)) <= 4096 and 1 <= int(m.group(2)) <= 4096):
        raise DomError(f"{where(sc)}: cần size=\"WxH\" (1..4096)")
    W, H = int(m.group(1)), int(m.group(2))
    if sc.text.strip():
        raise DomError(f"{where(sc)}: chữ '{sc.text.strip()[:24]}' phải nằm trong thẻ con")
    uses, edits, progs, loose, seen_other = [], {}, [], [], False
    for k in sc.kids:
        if k.tag == "use":
            if seen_other:
                raise DomError(f"{where(k)}: <use> đứng trước mọi con khác của <scene>")
            allow(k, ("package",))
            mu = re.fullmatch(r"([a-z0-9][a-z0-9_-]*(?:/[a-z0-9][a-z0-9_-]*)*)@([0-9]+\.[0-9]+\.[0-9]+)",
                              k.attrs.get("package", ""))
            if not mu or k.kids:
                raise DomError(f"{where(k)}: <use package=\"tên@X.Y.Z\"/>")
            pin = desc["packages"].get(mu.group(1))
            if pin is None:
                raise DomError(f"{where(k)}: gói {mu.group(1)} chưa ghim trong packages: của <description>")
            if pin["version"] != mu.group(2):
                raise DomError(f"{where(k)}: gói {mu.group(1)}@{mu.group(2)} khác bản ghim {pin['version']}")
            uses.append((mu.group(1), mu.group(2)))
            continue
        seen_other = True
        if k.tag != "script":
            (progs if k.tag == "program" else loose).append(k)
    scripts = []  # the fourth block, and <script for="canvas"> children of <scene>: out of the text, compiled apart
    for k in ([top["script"]] if "script" in top else []) + [k for k in sc.kids if k.tag == "script"]:
        if k.kids:
            raise DomError(f"{where(k)}: <script> chỉ có mã")
        allow(k, ("for", "budget", "seed"))
        if k in sc.kids and "for" not in k.attrs:
            raise DomError(f"{where(k)}: <script> trong <scene> cần for=\"id canvas\" (script của scene: khối thứ tư)")
        num = {}
        for a in ("budget", "seed"):
            if a in k.attrs and not re.fullmatch(r"[0-9]{1,9}", k.attrs[a]):
                raise DomError(f"{where(k)}: {a}=\"{k.attrs[a]}\" cần số")
            num[a] = int(k.attrs[a]) if a in k.attrs else None
        cv = k.attrs.get("for")
        scripts.append(dict(src=k.text, line=k.line, where=f'<script for="{cv}">' if cv else "<script>", canvas=cv,
                            **num))
    for k in walk(sc):
        if k.tag == "script" and k not in sc.kids:
            raise DomError(f"{where(k)}: <script for=…> là con trực tiếp của <scene>")
    motion = any(u[0] == "lumix/motion-css" for u in uses)
    edit = []  # (start, end, replacement), all inside the source
    for n in walk(sc):
        if n.tag in REMOVED_TAGS:
            raise DomError(f"{where(n)}: <{n.tag}> đã bỏ ở DOM 2: {REMOVED_TAGS[n.tag]}")
        for a in n.attrs:
            if a in REMOVED_ATTRS or (a.startswith("on") and len(a) > 2 and n.tag != "use"):
                hint = REMOVED_ATTRS.get(a, "on(\"enter:id\", f) trong <script>")
                raise DomError(f"{where(n)}: thuộc tính {a}= đã bỏ ở DOM 2: {hint}")
    for n in walk(sc):
        if n.tag == "use" and n not in sc.kids:
            raise DomError(f"{where(n)}: <use> chỉ là con trực tiếp của <scene>")
    for n in walk(sc):
        stag = src[n.off:n.inner]
        if n.tag == "script":
            end = src.index(">", n.inner_end) + 1
            edit.append((n.off, end, _blank(src[n.off:end])))
            continue
        if motion and n.tag in ("div", "area") and re.search(r"(^|\s)(in|out)[:-]", n.attrs.get("class", "")) and \
                not any(k.tag in CONTENT + ("text",) for k in walk(n)):
            raise DomError(f"{where(n)}: in:/out: chạy trên nội dung (text, img, video) trong div; div này không có "
                           "nội dung")
        if n.tag in ("short", "desc"):  # labels for Studio and the AI: not in the .pdom
            end = src.index(">", n.inner_end) + 1 if not stag.endswith("/>") else n.inner
            edit.append((n.off, end, _blank(src[n.off:end])))
            continue
        if n.tag == "use":
            edit.append((n.off, n.inner, _blank(stag)))
            continue
        attrs = {k: v for k, v in n.attrs.items() if k not in ("short", "desc", "edit")}
        if "edit" in n.attrs:
            items = n.attrs["edit"].split()
            bad = [i for i in items if i not in EDIT_ITEMS]
            if bad or not items or "id" not in n.attrs:
                raise DomError(f"{where(n)}: edit=\"{n.attrs['edit']}\": cần id và các mục trong "
                               f"{' '.join(EDIT_ITEMS)}")
            edits[n.attrs["id"]] = [(i, n.line) for i in items]
        if n.tag == "program":
            allow(n, ("id", "dur", "next", "when", "class", "style", "short", "desc"))
            pa = {k: v for k, v in attrs.items() if k not in ("class", "style")}
            ta = {k: v for k, v in attrs.items() if k in ("class", "style")}
            edit.append((n.off, n.inner, _tag("program", pa, stag)[:-1] + ">" + _tag("template", ta, "")))
            edit.append((n.inner_end, src.index(">", n.inner_end) + 1, "</template></program>"))
            continue
        name = {"text": "p", "div": "area"}.get(n.tag, n.tag)
        if name != n.tag or attrs != n.attrs:
            edit.append((n.off, n.inner, _tag(name, attrs, stag, stag.endswith("/>"))))
            if name != n.tag and not stag.endswith("/>"):
                edit.append((n.inner_end, src.index(">", n.inner_end) + 1, f"</{name}>"))
    usetext = "".join(f'@use "{a}@{b}"; ' for a, b in uses if css_package(a, packages))
    head = f'<screen><head><meta hardware width="{W}" height="{H}" />'
    st = top.get("style")
    if st is not None:
        if st.attrs or st.kids:
            raise DomError(f"{where(st)}: <style> chỉ có chữ CSS")
        edit.append((st.off, st.inner, head + "<style>" + usetext))
        edit.append((st.inner_end, src.index(">", st.inner_end) + 1, "</style></head>"))
    sopen = "" if st is not None else head + (f"<style>{usetext}</style>" if uses else "") + "</head>"
    if not progs:  # no <program>: the whole scene is one program that stays
        ta = {k: v for k, v in sc.attrs.items() if k in ("class", "style")}
        sopen += '<program id="scene">' + _tag("template", ta, "")
    elif set(sc.attrs) - {"size", "transition"}:
        raise DomError(f"{where(sc)}: class/style của <scene> chỉ khi không có <program> (đặt trên <program>)")
    else:  # elements outside every <program> (always shown, load clock): runs of them in a pseudo-program each
        run, runs = [], []
        for k in sc.kids:
            if k.tag in ("use", "script"):
                continue
            if k.tag == "program":
                runs += [run] if run else []
                run = []
            else:
                run.append(k)
        runs += [run] if run else []
        for i, r in enumerate(runs):
            last = r[-1]
            lend = last.inner if src[last.off:last.inner].endswith("/>") else src.index(">", last.inner_end) + 1
            edit.append((r[0].off, r[0].off, f'<program id="{GLOBAL}{i}"><template>'))
            edit.append((lend, lend, "</template></program>"))
    edit.append((sc.off, sc.inner, sopen + "\n" * src[sc.off:sc.inner].count("\n")))
    close = "</template></program></screen>" if not progs else "</screen>"
    edit.append((sc.inner_end, src.index(">", sc.inner_end) + 1, close))
    if "script" in top:
        s = top["script"]
        end = src.index(">", s.inner_end) + 1
        edit.append((s.off, end, _blank(src[s.off:end])))
    edit.append((dn.off, src.index(">", dn.inner_end) + 1, _blank(src[dn.off:src.index(">", dn.inner_end) + 1])))
    out, pos = [], 0
    for a, b, r in sorted(edit):
        if a < pos:
            raise DomError("lỗi của prepare.py: sửa chồng nhau")
        out += [src[pos:a], r]
        pos = b
    text = "".join(out) + src[pos:]
    assert text.count("\n") == src.count("\n"), "line numbers kept"
    text, _ = assign_ids(text)
    classes = {n.attrs["id"]: n.attrs.get("class", "").split() for n in walk(parse(text)) if "id" in n.attrs}
    return text, dict(desc=desc, size=(W, H), uses=uses, edit=edits, implicit=not progs, scripts=scripts,
                      classes=classes)


# ------------------------------------------------------------------ .pdom 3 sections: REQ, PARAMS, THEMES, NAMES

def check_when(when, w):
    atoms = [" ".join(t.split()) for t in re.split(r"[&|!()]", when)]
    if not any(atoms) or not all(WHEN.fullmatch(t) for t in atoms if t):
        raise DomError(f"{w}: when='{when}' sai cú pháp (time/date/weekday/:trạng_thái, & | ! ( ))")


def req_section(sc, ram):
    """REQ (id 8): lang u16 0x0200, target u8, kind u8, rt_min u16, n_native u16, natives u32 ascending,
    ram_bytes u32, template_hash u32 (FNV-1a 32 of template.id)."""
    d = sc.info["desc"]
    nat = sorted(set(sc.natives))
    if any(not 0 <= n <= 0xFFFFFFFF for n in nat) or len(nat) > 4096:
        raise DomError("REQ: số native sai")
    return struct.pack("<HBBHH", 0x0200, ("led", "tv").index(d["target"]), ("sign", "interactive", "game").index(
        d["kind"]), RT_MIN, len(nat)) + b"".join(struct.pack("<I", n) for n in nat) + struct.pack(
        "<II", ram, fnv(d["id"].encode()))


def _pval(ty, v, w):
    """A declared value -> its int32 slot value (as script.py's raw)."""
    if ty == "fix":
        return round(float(v) * 65536)
    if ty == "color":
        return color(v, w) if isinstance(v, str) else int(v)
    if ty == "bool":
        return int(bool(v))
    return int(v)


def check_edits(sc):
    """edit= items against the laid-out elements: a front-end refusal, so every backend (encode, dom2pdp) gets it."""
    by_id = {e["id"]: e for e in sc.els}
    for eid, items in sorted(sc.info["edit"].items()):
        e = by_id.get(eid)
        for item, line in items:
            w = f"dòng {line} id '{eid}' edit {item}"
            if e is None or e["kind"] == K_PROGRAM:
                raise DomError(f"{w}: phần tử không có bản ghi vẽ (program, chữ đã tách, …)")
            if item == "text" and e["kind"] != K_TEXT:
                raise DomError(f"{w}: edit text chỉ cho chữ")
            if item == "src" and (e["kind"] not in (K_IMAGE, K_VIDEO) or not e["asset"]):
                raise DomError(f"{w}: edit src chỉ cho img/video")
            if item == "value":
                raise DomError(f"{w}: edit value (qr): mã QR nướng lúc chuẩn bị thành các hình chữ nhật, card không có "
                               "bộ mã QR để vẽ lại; đổi nội dung thì nướng lại")
            if item == "to":
                raise DomError(f"{w}: edit to: chưa rõ nghĩa trong đặc tả (docs/10 3.1), chưa làm")


def param_rows(sc, els, s):
    """[(name, packed 32-byte record)] of PARAMS (docs/10 section 5), name_hash order. Record:
    name_hash u32, type u8, flags u8 (bit 0 param, bit 1 range, bits 2..3 lock role: 0 none 1 owner 2 manager 3 staff),
    cap u16 (str bytes; enum count;
    target prop in the high byte when type != str), def u32 (str/asset: string offset), min i32 (str/asset: default
    length), max i32, stale_ms u32, target u32 (uid, 0 = script / bindings only), then (.pdom 3.0 extension, rec_size
    32) script u8 (0xFF: none), slot_kind u8 (0 global int32, 1 string), slot u16."""
    rows, by_id = [], {e["id"]: e for e in els}

    def row(name, ty, flags, cap, dv, lo, hi, stale, target, script=0xFF, skind=0, slot=0, h=None):
        h = fnv(name.encode()) if h is None else h
        rows.append((name, struct.pack("<IBBHIiiIIBBH", h, PT[ty], flags, cap, dv & 0xFFFFFFFF,
                                       lo, hi, stale, target, script, skind, slot)))
    for d in sc.decls:  # the script's param / data
        w = f"dòng {d['line']} {d['kind']} {d['name']}"
        t = d["type"]
        base = "str" if t.startswith("str(") else "enum" if d["members"] else t
        if base not in PT:
            raise DomError(f"{w}: kiểu {t} chưa có trong PARAMS")
        fl = int(d["kind"] == "param") | (2 if d["range"] else 0) | ROLE_IDX[d["role"]] << 2
        lo, hi = (_pval(base, d["range"][0], w), _pval(base, d["range"][1], w)) if d["range"] else (0, 0)
        slot = (d["script"], 1 if d["slot"][0] == "s" else 0, d["slot"][1])
        h = d.get("hash", fnv(d["name"].encode()))  # the name hash rts_param_set looks up
        if base == "str":
            raw = d["raw"]
            row(d["name"], "str", fl, int(t[4:-1]), s(raw) if raw else 0, len(raw), 0, d["stale"] or 0, 0, *slot, h=h)
        else:
            row(d["name"], base, fl, len(d["members"]) if d["members"] else 0, d["raw"], lo, hi, d["stale"] or 0, 0,
                *slot, h=h)
    for name, f in sc.info["desc"]["fields"].items():  # <description> fields (scenes without script, or more)
        if name in getattr(sc, "field_decls", ()):
            continue  # declared to the bindings (fields_script): a row of the script's decls above
        w, t = f"<description> fields.{name}", f["type"]
        if f.get("lock") not in ROLE_IDX:
            raise DomError(f"{w}: lock owner|manager|staff")
        fl = int(bool(f.get("param"))) | ROLE_IDX[f.get("lock")] << 2
        stale = f.get("stale") or 0
        if not isinstance(stale, int) or stale < 0:
            raise DomError(f"{w}: stale: số ms")
        if t == "str":
            cap, dv = f.get("max", 32), f.get("default", "")
            if not isinstance(cap, int) or not 1 <= cap <= 96 or not isinstance(dv, str) or len(dv.encode()) > cap:
                raise DomError(f"{w}: str: max 1..96 byte, default ngắn hơn max")
            b = dv.encode()
            row(name, "str", fl, cap, s(b) if b else 0, len(b), 0, stale, 0)
            continue
        mem = f.get("members")
        if t == "enum" and not (isinstance(mem, list) and mem and all(isinstance(x, str) for x in mem)):
            raise DomError(f"{w}: enum cần members: [a, b]")
        try:
            dv = mem.index(f.get("default", mem[0])) if t == "enum" else _pval(t, f.get("default", 0), w)
            rng = ("min" in f or "max" in f) and t not in ("enum", "bool")
            lo = _pval(t, f.get("min", -(1 << 31)), w) if rng else 0
            hi = _pval(t, f.get("max", (1 << 31) - 1), w) if rng else 0
        except (ValueError, TypeError):
            raise DomError(f"{w}: default/min/max sai cho kiểu {t}") from None
        row(name, t, fl | (2 if rng else 0), len(mem) if t == "enum" else 0, dv, lo, hi, stale, 0)
    for eid, items in sorted(sc.info["edit"].items()):  # edit="text color hidden" (checked by layout: check_edits)
        e = by_id.get(eid)
        for item, line in items:
            if item == "text":
                row(f"{eid}.text", "str", 1, min(e["cap"] * 4, 1020), s(e["text"]) if e["text"] else 0,
                    len(e["text"]), 0, 0, e["uid"])
            elif item == "color":
                row(f"{eid}.color", "color", 1, RT_COLOR_P << 8, e["color"], 0, 0, 0, e["uid"])
            elif item == "hidden":
                row(f"{eid}.hidden", "bool", 1, (PROP_INV | RT_VISIBLE_P) << 8, int(e["hidden"]), 0, 0, 0, e["uid"])
            elif item == "src":  # an asset by name, of the same kind and size as the element's (board asset store)
                nb = e["asset"][0].encode()
                row(f"{eid}.src", "asset", 1, 0, s(nb), len(nb), 0, 0, e["uid"])
    rows.sort(key=lambda r: struct.unpack_from("<I", r[1])[0])
    for (n1, r1), (n2, r2) in zip(rows, rows[1:]):
        if r1[:4] == r2[:4]:
            raise DomError(f"tham số '{n1}' và '{n2}' trùng tên hoặc trùng mã băm")
    if len(rows) > 256:
        raise DomError("quá 256 tham số")
    return rows


def params_section(sc, els, s):
    rows = param_rows(sc, els, s)
    sc.param_names = [n for n, _ in rows]
    return struct.pack("<HH", len(rows), 32) + b"".join(r for _, r in rows)


def themes_section(sc, els, s):
    """THEMES (id 6, docs/10 section 6): n_theme u8, cur u8, n_slot u16; per theme name_hash u32, when_off u32,
    when_len u16, reserved u16; per slot uid u32, prop u8 (RT_COLOR / RT_ALPHA), reserved u8 x3, n_theme x i32.
    Theme 0 = the default (the records hold its values); cur = 0. None if the scene has no named theme."""
    th = sc.themes.get("themes") if sc.themes else None
    if not th or sc.themes.get("default") is None:
        return None
    if len(th) > 8:
        raise DomError("quá 8 theme")
    by_id = {e["id"]: e for e in els}
    slots = {}  # (element id, prop) -> [value per theme]

    def target(eid, prop, w):
        if prop == "border-color":
            ids = [f"{eid}.border"]
        elif prop == "color" and eid in sc.qr_ids:
            ids = sorted(i for i in by_id if i.startswith(eid + ".") and i[len(eid) + 1:].isdigit())
        else:
            ids = [eid]
        for i in ids:
            e = by_id.get(i)
            if e is None:
                raise DomError(f"{w}: '{i}' không có bản ghi để đổi {prop}")
            if prop in ("color", "background", "border-color") and e["kind"] not in (K_RECT, K_TEXT, K_BORDER,
                                                                                     K_CANVAS, K_IMAGE, K_VIDEO):
                raise DomError(f"{w}: '{i}' (kind {e['kind']}) không có màu để đổi (area không nền?)")
        return ids, RT_ALPHA_P if prop == "opacity" else RT_COLOR_P
    for ti, t in enumerate(th):
        for eid, props in sorted(t["diff"].items()):
            if eid not in by_id and any(i.startswith(eid + ".") for i in by_id) and eid not in sc.qr_ids:
                continue  # a text-split parent: its pieces carry their own (computed) props
            for prop, v in sorted(props.items()):
                w = f"theme {t['name']} id '{eid}' {prop}"
                if prop == "tracks":
                    raise DomError(f"{w}: track khác theo theme (--fx) chưa có ở .pdom 3 (THEMES chỉ đổi màu, độ mờ "
                                   "và màu của track viết bằng token); để --fx giống nhau giữa các theme")
                if prop in ("effect", "fx-background", "fx-border"):
                    raise DomError(f"{w}: hiệu ứng native khác theo theme chưa có (hiệu ứng không nhận tham số); "
                                   "dùng cùng giá trị cho mọi theme")
                if prop not in ("color", "background", "border-color", "opacity"):
                    raise DomError(f"{w}: thuộc tính theme chưa có")
                if prop == "background" and isinstance(v, str) and not v.strip().startswith("#") and \
                        re.match(r"\s*[a-z-]+\(", v) and not v.strip().startswith(("rgb", "hsl")):
                    raise DomError(f"{w}: nền '{v[:40]}' (vd gen(…), --bg-gen) theo theme chưa có ở .pdom 3 (chỉ màu); "
                                   "dùng fx-background với một hiệu ứng background/*")
                ids, rp = target(eid, prop, w)
                val = opacity(v, w) if prop == "opacity" else color(v, w)
                for i in ids:
                    e = by_id[i]
                    slots.setdefault((i, rp), [e["alpha"] if rp == RT_ALPHA_P else e["color"]] * len(th))[ti] = val
    out = struct.pack("<BBH", len(th), 0, len(slots))
    sc.themes_ver = 0x0101  # 1.1: the colour-token table after the slots (scripts' theme.<token>)
    for t in th:
        when = t["meta"].get("when", "").strip('"\'')
        if when:
            check_when(when, f"theme {t['name']}")
        wb = when.encode()
        out += struct.pack("<IIHH", fnv(t["name"].encode()), s(wb) if wb else 0, len(wb), 0)
    for (i, rp), vals in sorted(slots.items(), key=lambda x: (by_id[x[0][0]]["uid"], x[0][1])):
        out += struct.pack("<IB3x", by_id[i]["uid"], rp) + b"".join(struct.pack("<i", v) for v in vals)
    for t in th:  # THEMES 1.1: per theme the 7 colour tokens, in the order of script.py theme.<token>
        for tok in THEME_TOKENS:
            v = t["tokens"].get(tok)
            if v is None:
                raise DomError(f"theme {t['name']}: thiếu token {tok}")
            out += struct.pack("<I", color(v, f"theme {t['name']} {tok}"))
    return out


def deffs_section(sc):
    """DEFFS (id 9, ver 1.0, docs/11 section 4): count u16, rec_size u16 (44), then per distinct effect, by name_hash:
    name_hash u32 (FNV-1a 32 of "kind/name@version", the asset name), content_id 32 B, state_size u32, layer u8 (the
    catalog's default: 1 under, 2 over, 3 filter; an instance's own layer is in its record's param), flags u8 (the
    catalog's deff_flags: bit 0 OPAQUE, bit 1 ADD), state_per_px u16 (the catalog's; the loader sizes an instance's
    scratch from it before the module is there, for a hot attach)."""
    ents = {}
    for e, ent in sc.deffs:
        ents[f"{ent['name']}@{ent['version']}"] = ent
    rows = {}
    for full, ent in ents.items():
        h = fnv(full.encode())
        if h in rows:
            raise DomError(f"hiệu ứng {full} và {rows[h][0]} trùng name_hash: đổi tên một cái trong danh mục")
        rows[h] = (full, struct.pack("<I32sIBBH", h, bytes.fromhex(ent["content_id"]), ent["state_size"], ent["layer"],
                                     ent["flags"], ent["state_per_px"]))
    return struct.pack("<HH", len(rows), DEFF_REC) + b"".join(rows[h][1] for h in sorted(rows))


DEFF_HDR = 368  # the runtime's per-instance header (rt.c dinst_t, 16-aligned) on the 64-bit host that measures


def al16(n):
    return (n + 15) & ~15


def deff_ram(sc):
    """REQ.ram_bytes share of the native effects, exactly what the loader puts in the scene block (rt.c rt_deff_bytes
    + rt_load.c's AL16 + 16 per instance), box n = w * h px: AL16(DEFF_HDR + AL16(n) * P + AL16(state_per_px * n) +
    AL16(state_size)) + 16, P = output planes 3 (OPAQUE and no mask) or 4, + 4 source planes for a filter. Inputs and
    the mask are assets (the asset store holds them), not in the scene block."""
    tot = 0
    for e, ent in getattr(sc, "deffs", []):
        n = e["w"] * e["h"]
        planes = (3 if ent["flags"] & 1 and not e["mask"] else 4) + (4 if e["param"] == DEFF_LAYERS["filter"] else 0)
        tot += al16(DEFF_HDR + al16(n) * planes + al16(ent["state_per_px"] * n) + al16(ent["state_size"])) + 16
    return tot


def names_section(sc, els):
    """NAMES (id 7): count u16, then per name hash u32, kind u8 (1 element, 2 param, 3 theme, 4 program),
    len u8, the name (UTF-8)."""
    ent = [(e["uid"], 4 if e["kind"] == K_PROGRAM else 1, e["id"]) for e in els]
    ent += [(fnv(n.encode()), 2, n) for n in getattr(sc, "param_names", [])]
    ent += [(fnv(t["name"].encode()), 3, t["name"]) for t in (sc.themes.get("themes") or [] if sc.themes else [])]
    out = b""
    for h, k, n in ent:
        b = n.encode()
        if not 1 <= len(b) <= 255:
            raise DomError(f"tên '{n}' dài quá 255 byte")
        out += struct.pack("<IBB", h, k, len(b)) + b
    return struct.pack("<H", len(ent)) + out


# ------------------------------------------------------------------ scene -> .pdom

def section(sid, ver, payload):
    return struct.pack("<HHI", sid, ver, len(payload)) + payload


def encode(sc, only=None, source=None, ram=0):
    v3 = getattr(sc, "v3", False)
    strings, soff = bytearray(), {}

    def s(b):
        if b not in soff:
            soff[b] = len(strings)
            strings.extend(b)
        return soff[b]

    for e in sc.els:  # ADR-0141 attributes the .pdom record cannot carry: refused, not dropped
        if e.get("pdp_only"):
            raise DomError(f"dòng {e['line']} id '{e['id']}': {', '.join(e['pdp_only'])} chỉ có ở .pdp (v2/compiler/"
                           "dom2pdp.py), .pdom không mang")
    els = sorted(sc.els, key=lambda e: e["uid"])  # the board finds elements by binary search
    if only is not None:
        els = [dict(e, parent=0) for e in els if e["id"] == only]
        if not els:
            raise DomError(f"không có phần tử id '{only}'")
        if els[0]["kind"] not in (K_RECT, K_TEXT, K_IMAGE, K_VIDEO):
            raise DomError(f"id '{only}': chỉ vá được phần tử vẽ ra (hình, chữ, ảnh, video)")
    assets, aidx = [], {}
    erecs, arecs = bytearray(), bytearray()
    def aref(a, w):
        if not a:
            return 0xFFFF
        name, kind, aw, ah = a
        nb = name.encode()
        if not re.fullmatch(rb"[\x21-\x7e]{1,63}", nb):
            raise DomError(f"{w}: tên asset '{name}' phải 1..63 ký tự ASCII, không dấu cách")
        key = (nb, kind, aw, ah)
        if key not in aidx:
            aidx[key] = len(assets)
            assets.append(struct.pack("<IBBHHH", s(nb), len(nb), kind, aw, ah, 0))
        return aidx[key]

    for e in els:
        w = f"dòng {e['line']} id '{e['id']}'"
        ai = aref(e["asset"], w)
        toff, cap = s(e["text"]) if e["text"] else 0, e["cap"]
        if e["kind"] == K_DEFF:  # docs/11, see DEFF_RECORD: toff = input 0 | input 1 << 16, cap = mask (0xFFFF none)
            ins = [aref(x, w) for x in e["inputs"]] + [0xFFFF] * (2 - len(e["inputs"]))
            toff, cap = ins[0] | ins[1] << 16, aref(e["mask"], w)
        for v in (e["x"], e["y"], e["z"], e["sx"], e["sy"]):
            if not -32768 <= v <= 32767:
                raise DomError(f"{w}: số {v} ngoài int16")
        if not (0 <= e["w"] <= 32767 and 0 <= e["h"] <= 32767 and e["x"] + e["w"] <= 32767 and e["y"] + e["h"] <= 32767):
            raise DomError(f"{w}: hộp quá lớn")
        if e["font"] > 2:
            raise DomError(f"{w}: font @font-face không ghi được vào .pdom (dùng v2/compiler/dom2pdp.py)")
        a0 = len(arecs) // AREC
        for an in e["anims"]:
            arecs += struct.pack(AFMT, *an)
        idb = e["id"].encode()
        erecs += struct.pack(EFMT, e["uid"], e["parent"], e["kind"], int(e["hidden"]), e["alpha"], e["font"], e["x"], e["y"],
                             e["w"], e["h"], e["z"], e["sx"], e["sy"], ai, e["color"],
                             toff, len(e["text"]), cap,
                             s(e["bind"]) if e["bind"] else 0, len(e["bind"]), len(idb), len(e["anims"]), a0, e["style"],
                             s(idb), e["param"])
    hashes = {}
    for e in els:
        if e["bind"]:
            other = hashes.setdefault(fnv(e["bind"]), e["bind"])
            if other != e["bind"]:
                raise DomError(f"tên trường '{e['bind'].decode()}' và '{other.decode()}' trùng hash, đổi tên một cái")
    sect = b""
    if only is None and v3 and sc.info:  # REQ first: what the card must have (docs/10 section 7)
        sect += section(S_REQ, V1, req_section(sc, ram))
    if only is None and v3 and getattr(sc, "deffs", None):  # then the native effects it must find (docs/11 4)
        sect += section(S_DEFFS, V1, deffs_section(sc))
    if only is None and v3:  # PROGRAM 2.0 (docs/10 section 4); the first in the document enters first
        sect += section(S_PROGRAM, V2, struct.pack("<HH", len(sc.progs), PREC3) + b"".join(
            struct.pack("<IIIIHHHH", p["uid"], p["dur"], p["next"], s(p["when"]) if p["when"] else 0, len(p["when"]),
                        p["exit"], int(i == 0), 0) for i, p in enumerate(sc.progs)))
    if only is None and v3 and sc.info:
        sect += section(S_PARAMS, V1, params_section(sc, els, s))
        th = themes_section(sc, els, s)
        if th:
            sect += section(S_THEMES, sc.themes_ver, th)
        sect += section(S_NAMES, V1, names_section(sc, els))
    if only is None and not v3:
        sect += section(S_PROGRAM, V1, struct.pack("<HH", len(sc.progs), 16) + b"".join(
            struct.pack("<IIIHH", p["uid"], p["dur"], s(p["when"]) if p["when"] else 0, p["repeat"], len(p["when"]))
            for p in sc.progs))
    if only is None:
        if sc.events:
            evs = sorted(sc.events, key=lambda v: v[0])  # stable: document order within one element
            sect += section(S_EVENTS, V1, struct.pack("<HH", len(evs), 16) + b"".join(
                struct.pack("<IBBHII", u, k, len(nm), len(act), s(nm), s(act)) for u, k, nm, act in evs))
        for owner, ver, body in sc.scripts:
            sect += section(S_SCRIPT, ver, struct.pack("<I", owner) + body)
    tail = b""  # sections after the CRC: for Studio only, the board never reads them
    if only is None and not v3:  # .pdom 3: no Studio tail (tail_size 0)
        tail = section(S_HEAD, V1, sc.head) + (section(S_SOURCE, V1, zlib.compress(source, 9)) if source else b"")
    if len(els) > 65535 or len(arecs) // AREC > 65535:
        raise DomError("quá 65535 phần tử hoặc bước hoạt ảnh")
    hdr = struct.pack(HFMT, MAGIC, 3 if v3 else VER_MAJOR, VER_MINOR, HDR, sc.W, sc.H, 0, len(els), EREC,
                      len(arecs) // AREC, AREC, len(assets), SREC, len(strings), len(sect), len(tail))
    body = hdr + erecs + arecs + b"".join(assets) + bytes(strings) + sect
    return body + struct.pack("<I", zlib.crc32(body)) + tail


def prepare(src, only=None, source=True, size=None, warn=None, pdom=2, measure=None, base_dir=None, packages=None,
            deff_catalog=None, max_size=None):
    """.dom text (str or UTF-8 bytes) -> .pdom bytes. source: keep the text in a SOURCE section (not in patches).
    size: (w, h) of the target panel instead of <meta hardware>'s. warn: list for (id, text) of what does not fit.
    pdom: 2 (default) or 3 (docs/10_pdom_3.md; never a SOURCE section). deff_catalog: catalog.json of the native
    effects (default: find_catalog). REQ.ram_bytes = the loader's measure (measure: path of pdom_info), without
    it deff_ram (0 for a scene without effects). max_size: limit of the whole .pdom in bytes (None: PDOM_MAX, what
    the card takes); a bigger result is refused (check_size)."""
    if pdom not in (2, 3):
        raise DomError(f"--pdom {pdom}: chỉ 2 hoặc 3")
    raw = src if isinstance(src, bytes) else src.encode("utf-8")
    text, info = raw.decode("utf-8"), None
    if pdom == 3:  # DOM Script 2 file form (four blocks) -> the tree shape layout() reads, same lines
        norm, info = normalize_v2(text, packages)  # the file's own checks first (a <use> against its pin)
        check_packages(text, packages, deff_catalog)  # then every package installed and equal to its pin
        text = norm
    if pdom == 3:
        info["deff_catalog"] = deff_catalog
    sc = layout(text, size, warn, pdom, info, base_dir, packages) if pdom == 3 else layout(text, size, warn, pdom, info)
    out = encode(sc, only, raw if source else None, deff_ram(sc))
    if measure and only is None:  # REQ.ram_bytes: what the board's loader says this scene needs (pdom_info)
        out = encode(sc, only, None, measure_mem(measure, out, sc.W, sc.H))
    return check_size(out, max_size)


def check_size(out, max_size=None):
    """The whole .pdom (Studio tail included) against the card's limit: the loader refuses a bigger one (RTL_E_SIZE)."""
    lim = PDOM_MAX if max_size is None else max_size
    if len(out) > lim:
        raise DomError(f".pdom {len(out)} byte, quá trần {lim} byte của card: bớt phần tử, chữ hoặc bước hoạt ảnh")
    return out


def measure_mem(tool, pdom, w, h):
    """Runs the host tool (runtime/build/pdom_info: prints 'mem <bytes>') on a baked .pdom."""
    import subprocess
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        f = os.path.join(d, "m.pdom")
        open(f, "wb").write(pdom)
        r = subprocess.run([tool, f, str(w), str(h)], capture_output=True, text=True)
    m = re.search(r"^mem (\d+)$", r.stdout, re.M)
    if r.returncode or not m:
        raise DomError(f"--measure {tool}: {(r.stderr or r.stdout).strip()[:200]}")
    return int(m.group(1))


def check_sizes(src, sizes):
    """One .dom laid out for each panel size: [(w, h, 'ok' | 'tràn' | 'lỗi', [details])]."""
    out = []
    for w, h in sizes:
        warn = []
        try:
            prepare(src, source=False, size=(w, h), warn=warn)
            bad = [x for x in warn if len(x) == 2]
            out.append((w, h, "tràn" if bad else "ok", [f"#{x[0]}: {x[1]}" for x in bad + [x for x in warn if x not in bad]]))
        except DomError as ex:
            out.append((w, h, "lỗi", [str(ex)]))
    return out


def parse_size(v):
    m = re.fullmatch(r"([0-9]+)x([0-9]+)", v.strip())
    if not m or not (1 <= int(m.group(1)) <= 4096 and 1 <= int(m.group(2)) <= 4096):
        raise DomError(f"cỡ tấm '{v}' cần dạng RỘNGxCAO (1..4096)")
    return int(m.group(1)), int(m.group(2))


def assign_ids(src):
    """Give every element that needs one an id ('<tag><n>', unused, no uid clash), written into the text.
    Returns (new text, count). Nothing else in the text changes."""
    nodes = [n for n in walk(parse(src)) if n.tag in NEED_ID]
    used = {n.attrs["id"] for n in nodes if "id" in n.attrs}
    hashes = {fnv(i.encode()) for i in used}
    ins = []
    for n in nodes:
        if "id" in n.attrs:
            continue
        k = 1
        while f"{n.tag}{k}" in used or fnv(f"{n.tag}{k}".encode()) in hashes:
            k += 1
        eid = f"{n.tag}{k}"
        used.add(eid)
        hashes.add(fnv(eid.encode()))
        ins.append((n.off + 1 + len(n.tag), f' id="{eid}"'))
    for pos, t in sorted(ins, reverse=True):
        src = src[:pos] + t + src[pos:]
    return src, len(ins)


# ------------------------------------------------------------------ .pdom -> .dom

def walk_sections(b, o, n):
    out = []
    while n:
        if n < 8:
            raise DomError("phần (section) cụt")
        sid, ver, ln = struct.unpack_from("<HHI", b, o)
        if ln > n - 8:
            raise DomError(f"phần {sid}: độ dài {ln} vượt file")
        out.append((sid, ver, bytes(b[o + 8:o + 8 + ln])))
        o, n = o + 8 + ln, n - 8 - ln
    return out


def decode(b):
    if len(b) < HDR + 4 or b[:4] != MAGIC or b[4] != VER_MAJOR:
        raise DomError(f"không phải .pdom {VER_MAJOR}.x")
    hs, W, H, bg, ne, es, na, as_, nas, ss, strn, sectn, tailn = struct.unpack_from(HFMT, b)[3:]
    if hs < HDR or es < EREC or as_ < AREC or ss < SREC:
        raise DomError("đầu file sai")
    body = hs + ne * es + na * as_ + nas * ss + strn + sectn
    if len(b) != body + 4 + tailn or struct.unpack_from("<I", b, body)[0] != zlib.crc32(b[:body]):
        raise DomError("độ dài hoặc CRC sai")
    o = hs
    els = [dict(zip(EF, struct.unpack_from(EFMT, b, o + i * es))) for i in range(ne)]
    o += ne * es
    anims = [dict(zip(AF, struct.unpack_from(AFMT, b, o + i * as_))) for i in range(na)]
    o += na * as_
    assets = [struct.unpack_from("<IBBHHH", b, o + i * ss) for i in range(nas)]
    o += nas * ss
    return dict(W=W, H=H, bg=bg, els=els, anims=anims, assets=assets, str=bytes(b[o:o + strn]), body=body,
                sect=walk_sections(b, o + strn, sectn), tail=walk_sections(b, body + 4, tailn))


def hexc(c):
    return f"#{c:06x}"


def regenerate(d):
    """Records -> an equivalent .dom (the same records when prepared again). Lost: comments, formatting, attribute
    order and spelling (units, which of p/h1/h2/h3/span/div, CSS border vs <border>), @keyframes names."""
    st = d["str"]

    def S(off, n):
        return st[off:off + n].decode("utf-8")

    def attr(pairs):
        return "".join(f" {k}" if v is None else f' {k}="{escape(str(v), quote=True)}"' for k, v in pairs)

    secs = {}
    for sid, ver, p in d["sect"] + d["tail"]:
        secs.setdefault(sid, []).append((ver, p))
    by = {}
    for e in d["els"]:
        e["id"] = S(e["idoff"], e["idlen"])
        e["anims"] = d["anims"][e["a0"]:e["a0"] + e["na"]]
        by.setdefault(e["parent"], []).append(e)
    for v in by.values():
        v.sort(key=lambda e: e["z"])
    evs = {}
    if S_EVENTS in secs:
        p = secs[S_EVENTS][0][1]
        n, sz = struct.unpack_from("<HH", p)
        for i in range(n):
            u, _, nl, al, no, ao = struct.unpack_from("<IBBHII", p, 4 + i * sz)
            evs.setdefault(u, []).append((f"on{S(no, nl)}", S(ao, al)))
    script_txt, binds = "", {}  # binds: element id -> [(prop, expression)] from the SCRIPT section
    if S_SCRIPT in secs:
        mod = script_module()
        if mod is None:
            raise DomError("file có script nhưng thiếu dom/script.py để dựng lại")
        body = secs[S_SCRIPT][0][1][4:]
        try:
            script_txt = mod.decode(body)
            for t, prop, ex in mod.reverse(*mod.split(body))[1]:
                binds.setdefault(t, []).append((prop, ex))
        except mod.ScriptError as ex:
            raise DomError(f"phần SCRIPT: {ex}") from None
    head = secs[S_HEAD][0][1].decode("utf-8") if S_HEAD in secs else ""
    hw = [n for n in walk(parse(head)) if n.tag == "meta" and "hardware" in n.attrs]
    pitch = pitch_dmm(hw[0].attrs.get("pitch", ""), "head") if hw else 50
    css, kn = [], [0]

    def keys_css(e):
        ks = [a for a in e["anims"] if a["role"] == R_KEYS]
        if not ks:
            return []
        per, reps, ease = ks[0]["period"], ks[0]["reps"], ks[0]["flags"] & A_EASE
        delay = min(a["delay"] for a in ks)
        frames = {}
        for prop in sorted({a["prop"] for a in ks}):
            steps = [a for a in ks if a["prop"] == prop]
            pts = [(a["delay"] - delay, a["a"]) for a in steps]
            pts.append((steps[-1]["delay"] - delay + steps[-1]["dur"], steps[-1]["b"]))
            for t, v in pts:
                pm = -(-t * 1000 // per)
                if per * pm // 1000 != t:
                    raise DomError(f"id '{e['id']}': bước hoạt ảnh ở {t} ms không thành keyframe được")
                decl = {P_ALPHA: f"opacity:{v / 255:.6g}", P_X: f"left:{v - e['x']}px", P_Y: f"top:{v - e['y']}px",
                        P_COLOR: f"color:{hexc(v)}", P_SCALE: f"transform:scale({v / 256:.10g})"}.get(prop)
                if decl is None:
                    raise DomError(f"id '{e['id']}': thuộc tính hoạt ảnh {prop} không có trong CSS của tập con")
                frames.setdefault(pm, {})[decl.split(":")[0]] = decl
        kn[0] += 1
        name = f"k{kn[0]}"
        css.append(f"@keyframes {name} {{ " + " ".join(
            f"{pm / 10:g}% {{ {'; '.join(v.values())} }}" for pm, v in sorted(frames.items())) + " }")
        return [f"animation:{name} {per}ms {'ease-in-out' if ease else 'linear'} {reps or 'infinite'} {delay}ms"]

    def border_dom(b):
        bw, typ, sp = b["param"] & 255, b["param"] >> 8 & 255, b["param"] >> 16 & 255
        if not 1 <= typ <= len(BORDERS):
            raise DomError(f"id '{b['id']}': kiểu viền {typ} lạ")
        at = [("id", b["id"]), ("type", BORDERS[typ - 1]), ("width", bw), ("color", hexc(b["color"])), ("speed", sp)]
        return f"<border{attr(at + evs.get(b['uid'], []))} />"

    def content_dom(c, a):
        at, sty = [("id", c["id"])], []
        roles = {r: [x for x in c["anims"] if x["role"] & 7 == r] for r in (R_IN, R_OUT, R_SCROLL)}
        body = ""
        dyn = [ex for prop, ex in binds.get(c["id"], []) if prop == "text"]
        at += [("bind-" + prop.replace("_", "-"), ex) for prop, ex in binds.get(c["id"], []) if prop != "text"]
        if c["kind"] == K_CANVAS:
            tag = "canvas"
            if c["asset"] != 0xFFFF:
                ao, al_, _, aw, ah, _ = d["assets"][c["asset"]]
                at += [("sheet", S(ao, al_)), ("sheet-size", f"{aw}x{ah}"),
                       ("tile", f"{c['param'] & 255}x{c['param'] >> 8 & 255}")]
            sty.append(f"background:{hexc(c['color'])}")
        elif c["kind"] == K_TEXT:
            text, bind = S(c["toff"], c["tlen"]), S(c["boff"], c["blen"])
            if dyn:
                text = dyn[0]
            n, scroll = (0 if dyn else len(text)), roles[R_SCROLL]
            tag = "marquee" if scroll else "p"
            if bind:
                at.append(("datastream", bind))
            if c["cap"] != max(n, BIND_CAP if bind or dyn else 1):
                at.append(("max", c["cap"]))
            if scroll:
                x = scroll[0]
                horiz = x["prop"] == P_SRC_X
                ln, size = (n * FONT_W, c["w"]) if horiz else (FONT_H, c["h"])
                dr = ("left" if horiz else "up") if x["a"] == -size else ("right" if horiz else "down")
                gap = (x["b"] if dr in ("left", "up") else x["a"]) - ln
                sp = [s for s in range(1, 17) if scroll_ms(size + ln + gap, s, pitch) == x["dur"]]
                if not sp or gap < 0:
                    raise DomError(f"id '{c['id']}': tốc độ chữ chạy không khớp bảng speed")
                at += [("speed", sp[0])] + ([("direction", dr)] if dr != "left" else []) + \
                    ([("gap", gap)] if gap else [])
            sty.append(f"color:{hexc(c['color'])}")
            if c["font"] or c["style"]:
                sty.append(f"font-family:{FONTS[c['font']]}")
                al = {v: k for k, v in reversed(ALIGN.items())}.get(c["style"] & 3)
                va = {v: k for k, v in VALIGN.items()}.get(c["style"] & 12)
                over = c["style"] >> 8
                if c["style"] & ~0x31F or al is None or va is None or over >= len(OVERFLOW):
                    raise DomError(f"id '{c['id']}': kiểu chữ {c['style']:#x} không ứng với CSS nào")
                sty += [f"text-align:{al}"] if al != "left" else []
                sty += [f"vertical-align:{va}"] if va != "middle" or not c["font"] else []
                sty += ["white-space:normal"] if c["style"] & RT_WRAP else []
                sty += [f"text-overflow:{OVERFLOW[over]}"] if over else []
            tw = n * FONT_W
            if (not scroll or scroll[0]["prop"] == P_SRC_Y) and c["sx"] and not c["font"] and not c["style"]:
                al = {-((c["w"] - tw) // 2): "center", -(c["w"] - tw): "right"}.get(c["sx"]) if tw < c["w"] else None
                if al is None:
                    raise DomError(f"id '{c['id']}': src_x {c['sx']} không ứng với text-align nào")
                sty.append(f"text-align:{al}")
            body = escape(text, quote=False)
        elif c["kind"] in (K_IMAGE, K_VIDEO):
            tag = "img" if c["kind"] == K_IMAGE else "video"
            ao, al_, _, aw, ah, _ = d["assets"][c["asset"]]
            at += [("src", S(ao, al_)), ("width", aw), ("height", ah)]
            sty.append(f"background:{hexc(c['color'])}")
        else:
            raise DomError(f"id '{c['id']}': kind {c['kind']} không phải nội dung")
        if c["alpha"] != 255:
            sty.append(f"opacity:{c['alpha'] / 255:.6g}")
        if roles[R_IN] or roles[R_OUT]:
            ia, oa = (roles[R_IN] or [None])[0], (roles[R_OUT] or [None])[0]
            per = (ia or oa)["period"]
            names = []
            for x, ent in ((ia, True), (oa, False)):
                if x is None:
                    names.append("")
                    continue
                pr, mv = x["prop"], "fade" if x["prop"] == P_ALPHA else None
                if pr == P_FX_T and 2 <= x["role"] >> 3 < len(FX):
                    mv = FX[x["role"] >> 3]
                if pr in (P_SRC_X, P_SRC_Y):
                    size, base = (c["w"], c["sx"]) if pr == P_SRC_X else (c["h"], c["sy"])
                    d1, d2 = ("move-left", "move-right") if pr == P_SRC_X else ("move-up", "move-down")
                    off = (x["a"] if ent else x["b"]) - base
                    mv = {-size: d1 if ent else d2, size: d2 if ent else d1}.get(off)
                if mv is None:
                    raise DomError(f"id '{c['id']}': bước vào/ra không ứng với hiệu ứng nào")
                names.append(mv)
            want = (ia["dur"] if ia else 0, oa["dur"] if oa else 0)
            sp = [s for s in range(1, 17) if phases(s, names[0], names[1], per) == want]
            if not sp:
                raise DomError(f"id '{c['id']}': thời gian vào/ra không ứng với speed nào")
            at += [(k, v) for k, v in (("in", names[0]), ("out", names[1])) if v] + [("speed", sp[0])]
            delay = ia["delay"] if ia else oa["delay"] - (per - oa["dur"])
            if delay:
                at.append(("delay", f"{delay}ms"))
        if c["param"] and c["kind"] != K_CANVAS:
            at.append(("dur", f"{c['param']}ms"))
        sty += keys_css(c)
        at.append(("style", "; ".join(sty)))
        if c["flags"] & 1 and not a["flags"] & 1:
            at.append(("hidden", None))
        at += evs.get(c["uid"], [])
        return f"<{tag}{attr(at)} />" if tag in VOID else f"<{tag}{attr(at)}>{body}</{tag}>"

    def area_dom(a, ox=0, oy=0, parent=None):
        at, sty = [("id", a["id"]), ("rect", f"{a['x'] - ox},{a['y'] - oy},{a['w']},{a['h']}"), ("z", a["z"])], []
        if a["kind"] == K_RECT:
            sty.append(f"background:{hexc(a['color'])}")
        for c in by.get(a["uid"], []):
            if c["kind"] in (K_TEXT, K_IMAGE, K_VIDEO, K_CANVAS):
                pad = (c["y"] - a["y"], a["x"] + a["w"] - c["x"] - c["w"], a["y"] + a["h"] - c["y"] - c["h"],
                       c["x"] - a["x"])
                if any(pad):
                    sty.append("padding:" + " ".join(f"{v}px" for v in pad))
        if a["alpha"] != 255:
            sty.append(f"opacity:{a['alpha'] / 255:.6g}")
        sty += keys_css(a)
        if sty:
            at.append(("style", "; ".join(sty)))
        if a["flags"] & 1 and not (parent or {}).get("flags", 0) & 1:
            at.append(("hidden", None))
        at += evs.get(a["uid"], [])
        inner = [border_dom(k) if k["kind"] == K_BORDER else area_dom(k, a["x"], a["y"], a) if k["kind"] in
                 (K_RECT, K_GROUP) else content_dom(k, a) for k in by.get(a["uid"], [])]
        return f"  <area{attr(at)}>" + "".join(inner) + "</area>\n"

    out = ""
    if S_PROGRAM not in secs:
        raise DomError("thiếu phần PROGRAM")
    p = secs[S_PROGRAM][0][1]
    n, sz = struct.unpack_from("<HH", p)
    if n > 1 and any(a["role"] & 7 != R_SCROLL for a in d["anims"]):
        raise DomError("scene nhiều program có vào/ra hoặc hoạt ảnh: các bước đã dời theo giờ bắt đầu program, "
                       "chỉ dựng lại được từ phần SOURCE")

    def carry(u, above):  # prepare copies an area's moving loop onto everything inside it: drop the copies again
        for e in by.get(u, []):
            for a, mv in above:
                off = {P_X: e["x"] - a["x"], P_Y: e["y"] - a["y"]}
                cp = [dict(m, a=m["a"] + off[m["prop"]], b=m["b"] + off[m["prop"]]) for m in mv]
                if cp and e["anims"][-len(cp):] == cp:
                    e["anims"] = e["anims"][:-len(cp)]
            mv = [x for x in e["anims"] if x["prop"] in (P_X, P_Y)] if e["kind"] in (K_RECT, K_GROUP) else []
            carry(e["uid"], above + [(e, mv)])
    els = {e["uid"]: e for e in d["els"]}
    for i in range(n):
        u, dur, wo, rep, wl = struct.unpack_from("<IIIHH", p, 4 + i * sz)
        at = [("id", els[u]["id"])] + ([("dur", f"{dur}ms")] if dur else []) + ([("repeat", rep)] if rep else [])
        at += ([("when", S(wo, wl))] if wl else []) + evs.get(u, [])
        carry(u, [])
        out += f"<program{attr(at)}>\n<template>\n"
        out += "".join(area_dom(k) if k["kind"] != K_BORDER else f"  {border_dom(k)}\n" for k in by.get(u, []))
        out += "</template>\n" + (script_txt if i == 0 else "") + "</program>\n"
    style_el = ("<style>\n" + "\n".join(css) + "\n</style>") if css else ""  # nothing after it: head stays the same
    return f"<screen>\n<head>{head}{style_el}</head>\n{out}</screen>\n"


def unpack(b):
    """.pdom -> .dom bytes: the SOURCE section verbatim if present, else regenerated and proven equivalent."""
    if len(b) > 4 and b[:4] == MAGIC and b[4] == 3:
        raise DomError(".pdom 3 không dịch ngược được về .dom (docs/10 mục 1, đuôi Studio đã bỏ)")
    d = decode(b)
    for sid, ver, data in d["tail"]:
        if sid == S_SOURCE:
            return zlib.decompress(data)
    text = regenerate(d)
    if not same(prepare(text, source=False, size=(d["W"], d["H"])), b):
        raise DomError("không dựng lại được .dom tương đương từ các bản ghi (lỗi của prepare.py)")
    return text.encode("utf-8")


def same(a, b):
    """Equal .pdom, or equal but for the .dom line numbers inside the SCRIPT section (they follow the formatting):
    then the script trees print to the same text."""
    if a == b:
        return True
    da, db = decode(a), decode(b)
    mod = script_module()

    def norm(d):
        return [(i, v, mod.decode(p[4:]) if i == S_SCRIPT and mod else p) for i, v, p in d["sect"]]

    o = da["body"] - sum(8 + len(p) for _, _, p in da["sect"])  # first byte of the sections
    return a[:o] == b[:o] and norm(da) == norm(db) and da["tail"] == db["tail"]


# ------------------------------------------------------------------ command line

def main(argv):
    rest, only, size, sizes, pdom, meas, pkgs, cat, maxs, i = [], None, None, None, "2", None, None, None, None, 1
    while i < len(argv):
        if argv[i] in ("--only", "--size", "--check-sizes", "--pdom", "--measure", "--packages", "--deff-catalog",
                       "--max-size") and i + 1 < len(argv):
            only, size, sizes, pdom, meas, pkgs, cat, maxs = (argv[i + 1] if argv[i] == x else v for x, v in (
                ("--only", only), ("--size", size), ("--check-sizes", sizes), ("--pdom", pdom), ("--measure", meas),
                ("--packages", pkgs), ("--deff-catalog", cat), ("--max-size", maxs)))
            i += 2
            continue
        rest.append(argv[i])
        i += 1
    opts = {a for a in rest if a.startswith("--")}
    args = [a for a in rest if not a.startswith("--")]
    if opts - {"--no-source", "--list", "--assign-ids", "--unpack", "--deps", "--lock", "--json-errors"} or not args or \
            pdom not in ("2", "3") or (maxs is not None and not re.fullmatch(r"[0-9]{1,10}", maxs)):
        print(__doc__, file=sys.stderr)
        return 2
    try:
        if "--unpack" in opts:
            out = unpack(open(args[0], "rb").read())
            open(args[1], "wb").write(out)
            return 0
        raw = open(args[0], "rb").read()
        if sizes:
            rows = check_sizes(raw, [parse_size(v) for v in sizes.split(",")])
            print(f"{'cỡ':<9} {'kết quả':<8} chi tiết")
            for w, h, res, det in rows:
                print(f"{f'{w}x{h}':<9} {res:<8} {det[0] if det else ''}")
                for x in det[1:]:
                    print(f"{'':<18} {x}")
            return 0 if all(r[2] == "ok" for r in rows) else 1
        if "--deps" in opts:  # every package the file needs, transitively (JSON on stdout)
            import json
            ds = deps(raw.decode("utf-8"), [pkgs] if pkgs else None, cat)
            print(json.dumps([{k: d[k] for k in ("type", "name", "version", "found", "installed", "sha256", "pinned",
                                                  "via", "dir")} for d in ds], ensure_ascii=False, indent=1))
            return 0
        if "--lock" in opts:  # write the packages: block of <description>
            text = lock(raw.decode("utf-8"), [pkgs] if pkgs else None, cat)
            if text.encode("utf-8") != raw:
                open(args[0], "wb").write(text.encode("utf-8"))
            print(f"{args[0]}: packages: {len(deps(text, [pkgs] if pkgs else None, cat))} gói/hiệu ứng đã ghim")
            return 0
        if "--assign-ids" in opts:
            text, n = assign_ids(raw.decode("utf-8"))
            if n:
                open(args[0], "wb").write(text.encode("utf-8"))
            print(f"{args[0]}: thêm {n} id")
            return 0
        if "--list" in opts:
            for e in sorted(layout(raw.decode("utf-8"), parse_size(size) if size else None).els, key=lambda e: e["uid"]):
                print(f"{e['uid']:08x} {e['kind']} {e['x']} {e['y']} {e['w']} {e['h']} {e['id']}")
            return 0
        warn = []
        out = prepare(raw, only, "--no-source" not in opts, parse_size(size) if size else None, warn, int(pdom), meas,
                      os.path.dirname(os.path.abspath(args[0])), [pkgs] if pkgs else None, cat,
                      int(maxs) if maxs is not None else None)
        for x in warn:
            if len(x) == 2 or x[2] == "warn":
                print(f"cảnh báo: {args[0]}: #{x[0]}: {x[1]}", file=sys.stderr)
        open(args[1], "wb").write(out)
    except DomError as ex:
        if "--json-errors" in opts:
            import json
            if isinstance(ex, MissingPackages):
                j = dict(error="missing-package", packages=[dict(name=n, version=v, type=t)
                                                            for n, v, t in ex.packages])
            elif isinstance(ex, PackageHashError):
                j = dict(error="package-hash", packages=[dict(name=n, version=v, pinned=p, sha256=a, type=t)
                                                         for n, v, p, a, t in ex.rows])
            else:
                j = dict(error="dom", message=str(ex))
            print(json.dumps(j, ensure_ascii=False), file=sys.stderr)
        else:
            print(f"lỗi: {args[0]}: {ex}", file=sys.stderr)
        return 3 if isinstance(ex, MissingPackages) else 1
    except (IndexError, OSError, UnicodeDecodeError, zlib.error) as ex:
        print(f"{ex}\n{__doc__}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
