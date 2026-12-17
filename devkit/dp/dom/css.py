"""css.py: the Lumix CSS layer of prepare.py (docs/08_css_framework.md, docs/09_css_2.md). Resolved entirely at
prepare time.

A strict CSS subset (<style>, class, custom properties, var(), calc(), @media on the panel size, @theme, @apply,
@utility, @use) plus utility classes in the style of Tailwind, adapted to pixel panels. resolve() runs the cascade for
one panel size, lays out areas (row / col / stack containers, fractions, grow) and writes the result back into the
parsed .dom tree as the plain attributes and inline style prepare.py already understands. The board never sees a
class: the .pdom format is unchanged. Anything outside the subset is refused with its line and element id.

Vocabulary comes from packages (docs/09 section 7): `@use "lumix/base@0.1.0";` loads packages/lumix/base/index.dcss
(@utility, @theme, plain rules). One version of a package per scene. lumix.json "requires" loads first, under the
prefix the scene gives that package in its own @use (so `@use "lumix/base" as b; @use "lumix/motion-css";` loads
lumix/base once, as b). The effect/motion utilities (in: out: animate-* marquee speed dur ...) are still in
the core tables below until lumix/motion-css exists.

Role themes (docs/09 6). `@theme NAME [extends OTHER] { mood: …; when: "…"; env: indoor|outdoor|both; --bg: …; }`
declares a named theme; the first one (packages first, in @use order, then the scene) is the default. Every theme
has the nine ROLE_TOKENS (own or inherited through extends). Unnamed `@theme { … }` keeps its docs/08 meaning. When at
least one named theme exists (css.py does not see <description>, so that is the trigger for docs/09 6.1), a colour
code '#…' in the scene's rules, @utility bodies, class tokens or style attributes is refused; colours come from the
role tokens (var(--accent), or the colour utilities: text-ink, bg-bg-alt, border-line …).
resolve() resolves the tree once with the default theme and returns exactly what it returns without themes. Pass
`themes={}` to get the other themes as well (each resolved on a copy of the tree); the dict is filled with:
    {"default": "ngay" | None,                     # None: the scene has no named theme ("themes" is then [])
     "themes": [                                   # in declaration order, the default first
        {"name": "dem", "extends": "ngay" | None, "line": 12, "where": "<style>" | "gói …",
         "meta": {"mood": "…", "when": "time 18:00-06:00", "env": "indoor"},   # only the keys written (not inherited)
         "tokens": {"--bg": "#000000", …},         # all tokens after extends (the nine roles + any other --x)
         "diff": {element id: {prop: value}}},     # {} for the default theme
        …]}
diff lists, per element id, every computed CSS property whose value under this theme differs from the default theme
("tracks": when only --fx makes it differ, docs/09 6.3; value = the element's resolved n.tracks list under that theme),
as the computed CSS string (after var()/calc()): "color" (text record colour; qr: dark modules), "background" (area /
qr / canvas / media record colour), "border-color" (the colour of the area's '<id>.border' record), "opacity" (0..1,
the record's alpha = round(opacity * 255) as prepare.py does). Areas report only their non-inherited props; content
reports its computed ones. Any other property differing, a different box (rect) or an element present in one theme
and not in the other is a DomError naming the theme, element and property. Elements need an id.

text-split (docs/09 5). `text-split: char|word|line` on a <p>/<h1-3>/<span>/<div> with static text gives it <span>
children (id '<id>.<i>', .text, .split_off = character offset of the piece in ' '.join(text.split()), .split_of = the
parent; n.split = the mode). They are cascaded like any element (they inherit the parent's text props, have --i/--n and
:nth-child), and get their own attrs (style, in, out, delay, …). Text with {{ }} or datastream= is refused.
Hook prepare.py needs (content(), today it refuses any child of a text element): when c.split is set, lay out c as
now (font, box, alignment from the whole text), emit no record for c, and one K_TEXT record per span k with k's id,
style and effect attrs: char/word: x = c's text x + text_px(whole[:k.split_off], font), w = text_px(k.text, font),
y/h as c; line: one line per span, y = c's text y + i * LINE_H[font], x aligned per line.

Key tables (docs/09 9). `@track NAME { property: x|y|alpha|color|src_x|src_y|clip_x|clip_y|clip_w|clip_h|fx(NAME);
keys: P% V, …; mode: absolute|relative; }` (0% and 100% required) and the element property
`tracks: NAME DUR [DELAY] [enter|exit|loop|once] [N|infinite] [linear|ease], …` (var()/calc() anywhere, so
`calc(var(--i) * 80ms)` staggers; default phase loop, repeat infinite for loop and 1 otherwise, ease on). After layout
every element node in the cascade gets n.tracks (a list, [] when none), one dict per track:
    {"prop": "x"|"y"|"alpha"|"color"|"src_x"|"src_y"|"clip_x"|"clip_y"|"clip_w"|"clip_h"|"fx:<RT_FX name>",
     "keys": [(permille 0..1000, int value)],  # px (absolute: panel px; relative: offset), alpha 0..255,
                                                # colour 0xRRGGBB, fx position 0..32768
     "dur_ms": int > 0, "delay_ms": int,        # + the element's (inherited) delay property and the container's
                                                # stagger-* (not for exit), as in the attribute path
     "phase": "enter"|"exit"|"loop"|"once", "repeat": int (0 = infinite), "ease": bool, "relative": bool,
     "line": line of the @track (or @keyframes), "name": its name, "origin": where the tracks declaration came from,
     "tokens": [role token name or None per key]   # colour tracks only: the key is written var(--accent) (or
                                                # var(--accent, …)): a theme switch can follow it (docs/10 6, flag
                                                # bit 7); the value given is the default theme's
     "pct": [percentage str or None per key]}   # text-split pieces only, when a key is box-relative ('N%'): css.py
                                                # measures N% on the line's box (it does not know the piece's), the
                                                # baker should use floor(N * piece box / 100) instead
A name in tracks: is an @track or a scene @keyframes (shorthand: one track per property; opacity -> alpha,
color, left/top/translate -> x/y relative; it wins over a package track of the same name).
Values 'N%': x src_x clip_x clip_w of the element's box width, y src_y clip_y clip_h of its height, alpha of its own
alpha (opacity), fx of the whole effect. x/y on an area are always made absolute (relative: False, the area's
laid-out x/y added), so prepare.py's existing carry of an area's X/Y steps to its content and child areas (the
@keyframes path) applies unchanged; x/y on content stay as written. The fx names are prepare.py's FX table (read from
the kf_block callback's module). Rule 2 (one track per property and phase) and rule 4 (64 keys per element) are
refused with line and id.
Hook prepare.py needs: for every element e built from node n, append for each n.tracks dict t, between consecutive
keys (p0, v0), (p1, v1): (P_<prop>, (A_EASE if t.ease) | A_TRACK | PH_<phase> | (A_REL if t.relative), t.repeat,
role (fx: FX.index(name) << 3), v0, v1, t.delay_ms + dur*p0//1000, dur*(p1-p0)//1000, dur) like anim_keys does.
`@use "lumix/motion-css"` gives in:/out:/keep/speed/dur/delay/stagger/animate-*/repeat/ease as tracks (no in/out/
animation attributes); without it the built-in path is unchanged. in:X / out:X are the package utilities in-X / out-X
whenever the sheet has them, the core effect names otherwise.

Registered canvas packages (lumix.json "register": effect / background / border, consumed by the baker). Properties
`effect`, `fx-background`, `fx-border` on an area, or on the scene root / a program (their <template>); not
inherited. Value: comma-separated calls `name` or `name(arg, …, key value, …)`, or `none`; arguments are numbers,
lengths (px, %), times (ms, s), colours #…, keywords, var()/calc() (resolved here). css.py checks only that grammar.
After layout every element in the cascade gets n.fx = {"effect": [...], "background": [...], "border": [...]} ([]
when unset), one dict per call:
    {"name": str, "args": [resolved str], "named": {key: resolved str},
     "tokens": [role token or None per arg], "named_tokens": {key: role token or None},   # var(--accent) …
     "line": the element's line, "origin": where the declaration came from}
Themes: these properties may differ between themes only through arguments written as a role token (same calls,
same argument count and keys); the diff then holds "effect" / "fx-background" / "fx-border" = that theme's n.fx
list. The scene root's (a <template>'s) entries are keyed by its program's id.
A package with no CSS (no "entry" in lumix.json and no index.dcss, e.g. a script-only fx/snow) is an empty sheet.

Units and variants (docs/09 4, 8): 'Nmod' is 64 px on x (width left right padding-left/right marquee-gap) and 32 px on
y (height top bottom padding-top/bottom; gap: y in a col, x otherwise), rounded down. k1:…k7: and h1:…h5: (FRAMES,
HTIERS below). text-overflow: clip|ellipsis|scroll|shrink with scroll-direction/-gap/-speed (SCROLL below).
Standard library only.
"""
import copy
import json
import math
import os
import re
import sys
from fractions import Fraction

# A number of any length in the .dom is CSS like any other (css.ts has no digit limit): without this, CPython's
# 4300-digit int() limit turns 'repeat-999…', ':nth-child(999…)' or '@media (min-width: 999…px)' into a ValueError.
sys.set_int_max_str_digits(0)


class DomError(Exception):
    pass


# ------------------------------------------------------------------ vocabulary

FXS = ("fade", "move-left", "move-right", "move-up", "move-down", "slide-left", "slide-right", "slide-up",
       "slide-down", "wipe-left", "wipe-right", "wipe-up", "wipe-down", "curtain", "blinds", "dissolve")
BORDER_STYLES = ("solid", "dashed", "dotted", "double", "run", "chase", "rainbow", "blink", "glow", "gradient",
                 "pattern")
SPEED_MS = {3000 // s: s for s in range(1, 17)}  # enter/exit phase length (ms) -> speed 1..16 (prepare.phases)
# props a child takes from its parent when it does not set them (CSS inheritance; the effect props so that a class
# on an area reaches its content)
INHERITED = {"color", "font-family", "font-size", "text-align", "vertical-align", "white-space", "text-overflow", "enter", "exit",
             "speed", "delay", "cycle", "stay", "keep", "marquee", "marquee-gap", "duration"}
# Registered canvas packages (lumix.json "register", the baker): property -> n.fx kind. Not inherited; on areas and
# on the scene root / a program (their <template>).
FX_PROPS = {"effect": "effect", "fx-background": "background", "fx-border": "border"}
AREA = {"effect", "fx-background", "fx-border", "tracks", "background", "opacity", "animation-name", "animation-duration", "animation-timing-function",
        "animation-iteration-count", "animation", "z-index", "display", "visibility", "width", "height", "top",
        "left", "right", "bottom", "padding-top", "padding-right", "padding-bottom", "padding-left", "gap", "layout",
        "flex-grow", "justify-content", "align-items", "stagger", "border-width", "border-style", "border-color",
        "border-speed"}
CONTAINER = {"effect", "fx-background", "fx-border", "layout", "gap", "padding-top", "padding-right", "padding-bottom", "padding-left", "justify-content",
             "align-items", "stagger"}
TEXT = {"tracks", "text-split", "opacity", "animation-name", "animation-duration", "animation-timing-function", "animation-iteration-count",
        "animation", "display", "visibility"}
MEDIA_ELS = {"tracks", "opacity", "background", "animation-name", "animation-duration", "animation-timing-function",
             "animation-iteration-count", "animation", "display", "visibility"}
# <deff> (native effect, docs/11 3): its box, alpha, mask, tracks and display; no text or colour (the effect draws)
DEFF = {"top", "left", "right", "bottom", "width", "height", "z-index", "opacity", "mask", "tracks", "display",
        "visibility"}
DEFF_KINDS = ("effect", "background", "border", "text")  # the part before '/' of a native effect's name
OWN = {"area": AREA, "template": CONTAINER, "deff": DEFF, "canvas": {"background", "display", "visibility"}, "qr": {"display", "visibility", "color", "background", "opacity"},
       "img": MEDIA_ELS, "video": MEDIA_ELS, "border": set()}
TEXT_TAGS = ("p", "h1", "h2", "h3", "span", "div", "marquee")
KNOWN = AREA | INHERITED | TEXT | DEFF | {"padding", "border", "inset"}
# text-overflow: scroll and its parameters (docs/09 5). They are longhands of the engine props the marquee utilities
# set, so `marquee-right marquee-gap-10 speed-5` == `text-overflow: scroll; scroll-direction: right; scroll-gap: 10;
# scroll-speed: 5`. Without any scroll-* (or marquee-*) text-overflow: scroll is the runtime scroll (= text-scroll).
SCROLL = {"scroll-direction": "marquee", "scroll-gap": "marquee-gap", "scroll-speed": "speed"}
SHORTHANDS = ("padding", "inset", "border") + tuple(SCROLL)

# Core theme: breakpoints = real panel formats (multiples of the 64x32 module), named durations that are exact
# enter/exit speeds. The colour tokens (--color-*) live in the lumix/base package (docs/09 6.2).
THEME = {
    "--bp-w64": "64", "--bp-w128": "128", "--bp-w192": "192", "--bp-w256": "256", "--bp-h32": "0x32",
    "--bp-h64": "0x64",
    "--dur-fast": "300ms", "--dur-normal": "750ms", "--dur-slow": "1500ms",
}

# Shipped loop animations, written in the framework itself (the shipped components are in lumix/base).
BUILTIN = """
@keyframes pulse { 0% { opacity: 1 } 50% { opacity: 0.35 } 100% { opacity: 1 } }
@keyframes blink { 0% { opacity: 1 } 49.9% { opacity: 1 } 50% { opacity: 0 } 100% { opacity: 0 } }
@keyframes bounce { 0% { transform: translateY(0) } 50% { transform: translateY(-2) } 100% { transform: translateY(0) } }
@keyframes shake { 0% { transform: translateX(0) } 25% { transform: translateX(-1) } 75% { transform: translateX(1) } 100% { transform: translateX(0) } }
@keyframes rainbow { 0% { color: #ff0000 } 17% { color: #ffff00 } 33% { color: #00ff00 } 50% { color: #00ffff } 67% { color: #0040ff } 83% { color: #ff00ff } 100% { color: #ff0000 } }
"""
ANIM_DEFAULT = {"pulse": "1500ms", "blink": "1000ms", "bounce": "800ms", "shake": "400ms", "rainbow": "3000ms"}
NOT_YET = {  # effects of runtime/ that the .pdom format has no record for (docs/08 section 5)
    "bg-snow": "RT_GEN_SNOW", "bg-fire": "RT_GEN_FIRE", "bg-plasma": "RT_GEN_PLASMA"}


def where(n):
    i = n.attrs.get("id")
    return f"dòng {n.line} <{n.tag}" + (f' id="{i}"' if i else "") + ">"


# ------------------------------------------------------------------ utilities

def _px(v):
    v = v[1:-1] if v.startswith("[") and v.endswith("]") else v
    return v if re.fullmatch(r"-?[0-9]+", v) else None


def _ms(v, theme):
    if "--dur-" + v in theme:
        return theme["--dur-" + v]
    v = v[1:-1] if v.startswith("[") and v.endswith("]") else v
    return v + "ms" if re.fullmatch(r"[0-9]{1,7}", v) else v if re.fullmatch(r"[0-9]{1,7}(\.[0-9]{1,3})?m?s", v) else None


def _color(v, theme):
    if "--color-" + v in theme:
        return theme["--color-" + v]
    if v in ROLE_COLORS and "--" + v in theme:  # a role token of the active theme (docs/09 6, 7: text-accent)
        return theme["--" + v]
    if v.startswith("[") and v.endswith("]"):
        return v[1:-1]
    return None


# Core utilities that are not in a package yet: effects, motion, borders (docs/09 9, 10: lumix/motion-css later).
SIDES = {"marquee-gap": ("marquee-gap",)}
FIXED = {
    "keep": [("keep", "1")], "marquee": [("marquee", "left")], "static": [("marquee", "none")],
    "ease-linear": [("animation-timing-function", "linear")],
    "ease-in-out": [("animation-timing-function", "ease-in-out")],
    "repeat-infinite": [("animation-iteration-count", "infinite")], "animate-none": [("animation-name", "none")],
    "border": [("border-width", "1")],
}
for _a in ("left", "right", "up", "down"):
    FIXED["marquee-" + _a] = [("marquee", _a)]
for _a in BORDER_STYLES:
    FIXED["border-" + _a] = [("border-style", _a)]


def utility(name, theme, kfs):
    """One core utility (no variant prefix) -> [(prop, value)], or None if the core has no such utility."""
    if name in FIXED:
        return FIXED[name]
    m = re.fullmatch(r"(marquee-gap)-(.+)", name)
    if m and _px(m.group(2)) is not None:
        return [(k, _px(m.group(2))) for k in SIDES[m.group(1)]]
    m = re.fullmatch(r"(border)-(.+)", name)
    if m and _color(m.group(2), theme) is not None:
        return [("border-color", _color(m.group(2), theme))]
    m = re.fullmatch(r"border-([0-9]+)", name)
    if m:
        return [("border-width", m.group(1))]
    m = re.fullmatch(r"(border-speed|speed)-([0-9]+)", name)
    if m and 1 <= int(m.group(2)) <= 16:
        return [(m.group(1), m.group(2))]
    m = re.fullmatch(r"(dur|delay|cycle|stay|stagger)-(.+)", name)
    if m and _ms(m.group(2), theme) is not None:
        return [({"dur": "duration"}.get(m.group(1), m.group(1)), _ms(m.group(2), theme))]
    m = re.fullmatch(r"repeat-([0-9]+)", name)
    if m and 1 <= int(m.group(1)) <= 255:
        return [("animation-iteration-count", m.group(1))]
    m = re.fullmatch(r"animate-(.+)", name)
    if m and m.group(1) in kfs:
        return [("animation-name", m.group(1))]
    return None


# ------------------------------------------------------------------ @utility (docs/09 section 7)

VALUE_TYPES = ("px", "int", "fraction", "percent", "color", "ms", "track")
VALUE = re.compile(r"--value\(([^()]*)\)")


def _value_types(spec, ln, w):
    """'px, fraction, "full"' -> ['px', 'fraction', '"full"']; an unknown type is refused with its line."""
    out = []
    for t in spec.split(","):
        t = t.strip()
        if t not in VALUE_TYPES and not re.fullmatch(r'"[^"]+"|\'[^\']+\'', t):
            raise DomError(f"{w} dòng {ln}: --value({spec.strip()}): kiểu '{t}' không có "
                           f"({', '.join(VALUE_TYPES)}, hoặc chữ trong ngoặc kép)")
        out.append(t)
    return out


def value_of(t, arg, theme, tracks=()):
    """The argument of a 'name-*' utility read as type t -> the value written in the declaration, or None.
    px: N, -N, [N], [Nmod]; int: N, [-N]; fraction: a/b (b > 0); percent: 0..100 -> N/100, [0.35]; color: a --color-*
    token or anything in [...]; ms: N (ms), a --dur-* name, [N.Ns|Nms]; track: the name of an @track; "word":
    exactly that word."""
    br = arg[1:-1] if len(arg) > 2 and arg[0] == "[" and arg[-1] == "]" else None
    if t == "px":
        return _px(arg) if br is None or not re.fullmatch(r"-?[0-9]+(?:\.[0-9]+)?mod", br) else br
    if t == "int":
        return arg if re.fullmatch(r"[0-9]+", arg) else br if br is not None and re.fullmatch(r"-?[0-9]+", br) \
            else None
    if t == "fraction":
        return arg if re.fullmatch(r"[0-9]+/[0-9]+", arg) and int(arg.split("/")[1]) else None
    if t == "percent":
        if br is not None:
            return br if re.fullmatch(r"[0-9]+(?:\.[0-9]*)?|\.[0-9]+", br) else None
        return f"{int(arg) / 100:g}" if re.fullmatch(r"[0-9]+", arg) and int(arg) <= 100 else None
    if t == "color":
        return _color(arg, theme)
    if t == "ms":
        return _ms(arg, theme)
    if t == "track":
        return arg if arg in tracks else None
    return arg if arg == t[1:-1] else None


def _utility_def(sh, name, body, ln, w):
    """@utility name { decls } / @utility name-* { prop: --value(types) } -> sh.utils / sh.wild."""
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*(?:-\*)?", name):
        raise DomError(f"{w} dòng {ln}: @utility '{name}' sai tên (chữ, số, '-'; đối số: 'tên-*')")
    decls, types = _decls(body, ln, w), None
    if not decls:
        raise DomError(f"{w} dòng {ln}: @utility {name} rỗng")
    for k, v, l2 in decls:
        if k == "@apply":
            raise DomError(f"{w} dòng {l2}: @apply trong @utility chưa có (viết khai báo)")
        if not k.startswith("--") and k not in KNOWN and k not in SHORTHANDS:
            raise DomError(f"{w} dòng {l2}: @utility {name}: CSS '{k}' chưa có trong tập con")
        for m in VALUE.finditer(v):
            ts = _value_types(m.group(1), l2, w)
            types = types or ts
        if "--value" in VALUE.sub("", v):
            raise DomError(f"{w} dòng {l2}: --value(...) sai")
    wild = name.endswith("-*")
    if wild and types is None:
        raise DomError(f"{w} dòng {ln}: @utility {name}: tên có '*' cần --value(kiểu, ...) trong khai báo")
    if not wild and types is not None:
        raise DomError(f"{w} dòng {ln}: @utility {name}: --value(...) chỉ dùng trong tiện ích 'tên-*'")
    _add_utility(sh, dict(name=name, wild=wild, prefix=name[:-1] if wild else name, decls=decls, types=types or [],
                          line=ln, w=w))


def _add_utility(sh, u):
    o = sh.utils.get(u["name"]) or next((x for x in sh.wild if x["name"] == u["name"]), None)
    if o is not None:
        raise DomError(f"{u['w']} dòng {u['line']}: @utility {u['name']} trùng tên với {o['w']} dòng {o['line']}")
    if u["wild"]:
        sh.wild.append(u)
        sh.wild.sort(key=lambda x: -len(x["prefix"]))  # longest prefix first (inset-x-* before inset-*), stable
    else:
        sh.utils[u["name"]] = u


def _has_utility(sh, name):
    return name in sh.utils or any(name.startswith(x["prefix"]) and len(name) > len(x["prefix"]) for x in sh.wild)


class _Mismatch(Exception):
    pass


def sheet_utility(name, n, sh, origin):
    """A @utility of the loaded packages / the scene -> ([(prop, value)], None); (None, (utility, argument)) when
    only the argument type is wrong; (None, None) when no @utility has that name."""
    u = sh.utils.get(name)
    cands = [(u, None)] if u else [(x, name[len(x["prefix"]):]) for x in sh.wild
                                   if name.startswith(x["prefix"]) and len(name) > len(x["prefix"])]
    miss = None
    for u, arg in cands:
        def rep(m):
            for t in [t.strip() for t in m.group(1).split(",")]:
                r = value_of(t, arg, sh.theme, sh.track_names)
                if r is not None:
                    return r
            raise _Mismatch
        try:
            out = []
            for k, v, ln in u["decls"]:
                v = VALUE.sub(rep, v) if arg is not None else v
                out += longhand(k, v, n, f"{origin} ({u['w']} dòng {ln})")
            return out, None
        except _Mismatch:
            miss = miss or (u, arg)
    return None, miss


def _type_examples(t, theme):
    if t == "color":
        return [k[8:] for k in theme if k.startswith("--color-")]
    return {"px": ["1"], "int": ["1"], "fraction": ["1/2"], "percent": ["50"], "ms": ["300"], "track": []}.get(t, [t[1:-1]])


def examples(sh):
    """Names for 'did you mean' (every fixed utility, one of each numeric family, theme tokens)."""
    theme, kfs = sh.theme, sh.kfs
    out = list(sh.utils) + list(FIXED)
    for u in sh.wild:
        out += [u["prefix"] + a for t in u["types"] for a in _type_examples(t, theme)]
    out += [f"{p}-1" for p in SIDES] + ["border-2", "speed-4", "border-speed-4", "repeat-2"]
    out += [f"{k}-{t[6:]}" for t in theme if t.startswith("--dur-") for k in ("dur", "delay", "cycle", "stay",
                                                                              "stagger")]
    out += [f"border-{t[8:]}" for t in theme if t.startswith("--color-")]
    out += [f"animate-{k}" for k in kfs] + [f"in:{f}" for f in FXS] + [f"out:{f}" for f in FXS]
    out += [f"{t[5:]}:" for t in theme if t.startswith("--bp-")]
    out += ["wide:", "tall:"] + [f"k{i}:" for i in range(1, 8)] + [f"h{i}:" for i in range(1, 6)]
    return out


# ------------------------------------------------------------------ stylesheet

class Sheet:
    fx_names = None  # RT_FX names (build_sheet sets them from prepare.py's FX table)

    def __init__(self):
        self.rules, self.kfs, self.theme, self.order = [], {}, {}, 0
        self.utils, self.wild, self.uses = {}, [], []  # @utility name -> def; 'name-*' defs; @use statements
        self.fonts = []  # @font-face of the scene's <style>: dict(family, src, ranges, line, w) (_font_face)
        self.named = []  # @theme NAME [extends OTHER] { meta; tokens } in the order written
        self.tracks = {}  # @track name -> dict(prop, keys [(permille, raw value)], relative, line, w)
        self.kf_at = {}  # @keyframes name -> (line, where, body as written)
        self.track_names = set()  # what 'tracks:' and the 'track' value type accept: @track and scene @keyframes


USE_AT = re.compile(r"@use\b")


def _blocks(text, line0, w):
    """Top-level items of a stylesheet: (head, body, line); a statement ending in ';' (only @use) has body None.
    Comments are kept as spaces (line numbers stay)."""
    text = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), text, flags=re.S)
    i, out = 0, []
    while True:
        while i < len(text) and text[i].isspace():
            i += 1
        if i >= len(text):
            return out
        if USE_AT.match(text, i):
            j, b = text.find(";", i), text.find("{", i)
            if j < 0 or 0 <= b < j:
                raise DomError(f"{w} dòng {line0 + text.count(chr(10), 0, i)}: @use cần kết thúc bằng ';'")
            out.append((text[i:j].strip(), None, line0 + text.count("\n", 0, i)))
            i = j + 1
            continue
        j = text.find("{", i)
        if j < 0:
            raise DomError(f"{w} dòng {line0 + text.count(chr(10), 0, i)}: '{text[i:i + 30].strip()}' thiếu {{ }}")
        depth, k = 0, j
        while k < len(text):
            depth += {"{": 1, "}": -1}.get(text[k], 0)
            if depth == 0:
                break
            k += 1
        if depth:
            raise DomError(f"{w} dòng {line0 + text.count(chr(10), 0, i)}: thiếu '}}'")
        out.append((text[i:j].strip(), text[j + 1:k], line0 + text.count("\n", 0, i)))
        i = k + 1


def _decls(body, line, w):
    out = []
    for d in body.split(";"):
        ln = line + body.count("\n", 0, body.find(d)) if d else line
        d = d.strip()
        if not d:
            continue
        if d.startswith("@apply"):
            out.append(("@apply", d[6:].split(), ln))
            continue
        if ":" not in d or "{" in d:
            raise DomError(f"{w} dòng {ln}: khai báo '{d[:30]}' sai")
        k, v = d.split(":", 1)
        if "!important" in v:
            raise DomError(f"{w} dòng {ln}: !important chưa có trong tập con")
        out.append((k.strip().lower(), v.strip(), ln))
    return out


SEL = re.compile(r"([a-z][a-z0-9]*)?((?:[.#][A-Za-z_][A-Za-z0-9_-]*|:first-child|:last-child|:nth-child\([^()]*\))*)")
SEL_SUBSET = "thẻ, .class, #id, :first-child, :last-child, :nth-child(), 'A B', danh sách ','"


def _nth(arg):
    """:nth-child() argument -> (a, b) of a*k + b (k >= 0), or None."""
    if arg in ("odd", "even"):
        return (2, 1) if arg == "odd" else (2, 0)
    m = re.fullmatch(r"([+-]?[0-9]*)n([+-][0-9]+)?", arg)
    if m:
        a = m.group(1)
        return (1 if a in ("", "+") else -1 if a == "-" else int(a)), int(m.group(2) or 0)
    return (0, int(arg)) if re.fullmatch(r"[+-]?[0-9]+", arg) else None


def _selector(s, ln, w):
    parts = re.sub(r"\(([^()]*)\)", lambda m: "(" + "".join(m.group(1).split()) + ")", s).split()
    if not 1 <= len(parts) <= 2:
        raise DomError(f"{w} dòng {ln}: selector '{s}' chưa có trong tập con ({SEL_SUBSET})")
    out = []
    for p in parts:
        m = SEL.fullmatch(p)
        if not m or not p:
            raise DomError(f"{w} dòng {ln}: selector '{s}' chưa có trong tập con ({SEL_SUBSET})")
        ids = re.findall(r"#([A-Za-z0-9_-]+)", m.group(2))
        if len(ids) > 1:
            raise DomError(f"{w} dòng {ln}: selector '{s}': hai #id")
        pseudo = []
        for kind, arg in re.findall(r":(first-child|last-child|nth-child)(?:\(([^()]*)\))?", m.group(2)):
            if kind == "nth-child":
                ab = _nth(arg.lower())
                if ab is None:
                    raise DomError(f"{w} dòng {ln}: selector '{s}': :nth-child({arg}) cần n, odd, even hoặc an+b")
                pseudo.append(ab)
            else:
                pseudo.append((0, 1) if kind == "first-child" else "last")
        classes = set(re.findall(r"\.([A-Za-z0-9_-]+)", m.group(2)))
        out.append((m.group(1), classes, ids[0] if ids else None, tuple(pseudo)))
    spec = (sum(c[2] is not None for c in out), sum(len(c[1]) + len(c[3]) for c in out),
            sum(c[0] is not None for c in out))
    return out, spec


MEDIA = re.compile(r"\(\s*(min|max)-(width|height)\s*:\s*([0-9]+)(px)?\s*\)")


def _media(cond, ln, w):
    tests = []
    for t in cond.split(" and "):
        m = MEDIA.fullmatch(t.strip())
        if not m:
            raise DomError(f"{w} dòng {ln}: @media '{cond}' chưa có (chỉ (min|max-width|height: N) nối bằng and)")
        tests.append((m.group(1), m.group(2), int(m.group(3))))
    return tests


def media_ok(tests, W, H):
    return all((W if d == "width" else H) >= n if mm == "min" else (W if d == "width" else H) <= n
               for mm, d, n in tests)


USE = re.compile(r"""@use\s+(["'])([a-z0-9_-]+(?:/[a-z0-9][a-z0-9_-]*)*)(?:@([0-9]+\.[0-9]+\.[0-9]+))?\1"""
                 r"(?:\s+as\s+([A-Za-z][A-Za-z0-9_-]*))?")


def parse_sheet(sh, text, line0, w, keyframes):
    """Adds the rules, @keyframes (via keyframes(name, body, line)), @theme, @utility and @use of one <style> (or
    one package's index.dcss) to sh."""
    for head, body, ln in _blocks(text, line0, w):
        if body is None:
            m = USE.fullmatch(head)
            if not m:
                raise DomError(f"{w} dòng {ln}: '{head}' sai; viết @use \"gói@X.Y.Z\"; hoặc @use \"gói\" as tiền_tố;")
            sh.uses.append((m.group(2), m.group(3), m.group(4), ln, w))
        elif head.startswith("@utility"):
            _utility_def(sh, head[8:].strip(), body, ln, w)
        elif head.startswith("@track"):
            _track_def(sh, head[6:].strip(), body, ln, w)
        elif head.startswith("@keyframes"):
            name = head[10:].strip()
            if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_-]*", name):
                raise DomError(f"{w} dòng {ln}: @keyframes '{name}' sai tên")
            if name in sh.kfs:
                raise DomError(f"{w} dòng {ln}: @keyframes {name} trùng tên")
            sh.kfs[name] = keyframes(name, body, ln)
            sh.kf_at[name] = (ln, w, body)
        elif head.startswith("@theme") and head != "@theme":
            _named_theme(sh, head, body, ln, w)
        elif head == "@theme":
            for k, v, l2 in _decls(body, ln, w):
                if not k.startswith("--"):
                    raise DomError(f"{w} dòng {l2}: @theme chỉ có biến --tên")
                sh.theme[k] = v
        elif head.startswith("@media"):
            tests = _media(head[6:].strip(), ln, w)
            for h2, b2, l2 in _blocks(body, ln, w):
                _rule(sh, h2, b2, l2, w, tests)
        elif head == "@font-face":
            sh.fonts.append(_font_face(body, ln, w))
        elif head.startswith("@"):
            raise DomError(f"{w} dòng {ln}: '{head.split()[0]}' chưa có trong tập con (@keyframes, @theme, @media, "
                           "@utility, @use, @track, @font-face)")
        else:
            _rule(sh, head, body, ln, w, [])


def _font_face(body, ln, w):
    """@font-face { font-family: "Tên"; src: url("fonts/x.ttf"); [unicode-range: U+0030-0039, U+20AB;] } -> dict.
    The file (TTF/OTF) is relative to the scene's asset directory; prepare.py opens it, the v2 compiler bakes its glyphs
    (v2/compiler/fonts.py TtfFont). unicode-range: the characters a live text may show (default in TtfFont)."""
    d = {k: (v, l2) for k, v, l2 in _decls(body, ln, w)}
    for k, (_, l2) in d.items():
        if k not in ("font-family", "src", "unicode-range"):
            raise DomError(f"{w} dòng {l2}: @font-face: '{k}' chưa có (font-family, src, unicode-range)")
    fam = d.get("font-family", ("", ln))[0].strip("'\" ").lower()
    m = re.fullmatch(r"url\(\s*(['\"]?)([^'\"()]+)\1\s*\)", d.get("src", ("", ln))[0])
    if not fam or not m:
        raise DomError(f"{w} dòng {ln}: @font-face cần font-family: \"Tên\"; src: url(\"fonts/x.ttf\");")
    ranges = []
    for r in filter(None, (x.strip() for x in d.get("unicode-range", ("", ln))[0].split(","))):
        mr = re.fullmatch(r"[uU]\+([0-9A-Fa-f]{1,6})(?:-([0-9A-Fa-f]{1,6}))?", r)
        lo, hi = (int(mr.group(1), 16), int(mr.group(2) or mr.group(1), 16)) if mr else (1, 0)
        if not lo <= hi <= 0x10FFFF:
            raise DomError(f"{w} dòng {d['unicode-range'][1]}: unicode-range '{r}' sai (U+XXXX hoặc U+XXXX-YYYY)")
        ranges.append((lo, hi))
    return dict(family=fam, src=m.group(2), ranges=ranges, line=ln, w=w)


# ------------------------------------------------------------------ @track (docs/09 section 9)

TRACK_PROPS = ("x", "y", "alpha", "color", "src_x", "src_y", "clip_x", "clip_y", "clip_w", "clip_h")
TRACK_W = ("x", "src_x", "clip_x", "clip_w")  # 'N%' is N % of the element's box width (the others: height)
PHASES = ("enter", "exit", "loop", "once")
MAX_KEYS = 64  # per element (docs/09 9 rule 4)
# RT_FX_* names, used only when the caller's keyframes callback does not carry prepare.py's FX table
RT_FX_FALLBACK = ("none", "fade", "slide-left", "slide-right", "slide-up", "slide-down", "wipe-left", "wipe-right",
                  "wipe-up", "wipe-down", "curtain", "blinds", "dissolve")


def _top_split(text, sep=","):
    """Split at sep outside parentheses."""
    out, depth, cur = [], 0, ""
    for ch in text:
        depth += {"(": 1, ")": -1}.get(ch, 0)
        if ch == sep and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    return out + [cur]


def _track_def(sh, name, body, ln, w):
    """@track NAME { property: x|…|fx(name); keys: P% V, …; mode: absolute|relative; }"""
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_-]*", name):
        raise DomError(f"{w} dòng {ln}: @track '{name}' sai tên")
    if name in sh.tracks:
        raise DomError(f"{w} dòng {ln}: @track {name} trùng tên với dòng {sh.tracks[name]['line']}")
    d = {k: (v, l2) for k, v, l2 in _decls(body, ln, w)}
    for k in d:
        if k not in ("property", "keys", "mode"):
            raise DomError(f"{w} dòng {d[k][1]}: @track {name}: '{k}' không có (property, keys, mode)")
    if "property" not in d or "keys" not in d:
        raise DomError(f"{w} dòng {ln}: @track {name} cần property và keys")
    prop = d["property"][0].strip()
    m = re.fullmatch(r"fx\(\s*([a-z-]+)\s*\)", prop)
    if m:
        prop = "fx:" + m.group(1)
        if m.group(1) not in sh.fx_names or m.group(1) == "none":
            raise DomError(f"{w} dòng {d['property'][1]}: @track {name}: fx({m.group(1)}) không có trong RT_FX "
                           f"({', '.join(x for x in sh.fx_names if x != 'none')})")
    elif prop not in TRACK_PROPS:
        raise DomError(f"{w} dòng {d['property'][1]}: @track {name}: property '{prop}' không có "
                       f"({' '.join(TRACK_PROPS)}, fx(tên))")
    mode = d.get("mode", ("absolute", ln))[0].strip()
    if mode not in ("absolute", "relative"):
        raise DomError(f"{w} dòng {d['mode'][1]}: @track {name}: mode absolute|relative")
    keys = {}
    for k in _top_split(d["keys"][0]):
        km = re.fullmatch(r"\s*([0-9]{1,3}(?:\.[0-9]+)?)%\s+(\S.*?)\s*", k)
        pm = round(float(km.group(1)) * 10) if km else None
        if pm is None or pm > 1000:
            raise DomError(f"{w} dòng {d['keys'][1]}: @track {name}: khoá '{k.strip()}' cần 'P% giá_trị' (0..100%)")
        if pm in keys:
            raise DomError(f"{w} dòng {d['keys'][1]}: @track {name}: hai khoá ở {km.group(1)}%")
        keys[pm] = km.group(2)
    if 0 not in keys or 1000 not in keys:
        raise DomError(f"{w} dòng {d['keys'][1]}: @track {name}: cần khoá 0% và 100%")
    sh.tracks[name] = dict(prop=prop, keys=sorted(keys.items()), relative=mode == "relative", line=ln, w=w)


def _track_value(prop, raw, n, env, box, alpha, origin):
    """One key value -> (int in runtime units (px; alpha 0..255; colour 0xRRGGBB; fx position 0..32768), the
    percentage written for a box-relative key or None).
    'N%': x src_x clip_x clip_w -> of the box width, y src_y clip_y clip_h -> of the box height, alpha -> of the
    element's own alpha, fx -> of the whole effect."""
    unit = (64 if prop in TRACK_W else 32) if prop not in ("alpha", "color") and not prop.startswith("fx:") else None
    v = subst(raw, env, n, origin, unit).strip()
    pc = re.fullmatch(r"(-?[0-9]+(?:\.[0-9]+)?)%", v)
    try:
        if prop == "color":
            m = re.fullmatch(r"#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{3})", v)
            if not m:
                raise ValueError
            h = m.group(1) if len(m.group(1)) == 6 else "".join(c * 2 for c in m.group(1))
            return int(h, 16), None
        if prop.startswith("fx:"):
            f = Fraction(pc.group(1)) / 100 if pc else Fraction(v)
            if not 0 <= f <= 1:
                raise ValueError
            return round(f * 32768), None
        if prop == "alpha":
            r = alpha * Fraction(pc.group(1)) / 100 if pc else Fraction(int(v))
            if not 0 <= r <= 255:
                raise ValueError
            return math.floor(r), None
        if pc:
            return math.floor(Fraction(pc.group(1)) * (box[2] if prop in TRACK_W else box[3]) / 100), pc.group(1)
        return int(v.removesuffix("px")), None
    except (ValueError, ZeroDivisionError):
        raise DomError(f"{where(n)}: {origin}: '{raw}' -> '{v}' không phải giá trị của {prop} "
                       "(px | N% ; alpha 0..255 | N% ; color #rrggbb ; fx 0..1 | N%)") from None


def _tracks_of(n, sh, ctx):
    """n.tracks from its computed 'tracks' (after layout: % of the box, absolute x/y of areas). See the module
    docstring for the dict shape."""
    n.tracks = []
    if "tracks" not in n.own or n.props["tracks"][0].strip() in ("", "none"):
        return
    val, o = n.props["tracks"]
    env = n.env
    box = _box_of(n)
    alpha = 255
    if n.tag != "template":
        ov = _get(n, "opacity", "1")
        try:
            alpha = max(0, min(255, round(float(ov) * 255)))
        except (ValueError, OverflowError):
            raise DomError(f"{where(n)}: {n.props['opacity'][1]}: opacity '{ov}' sai (số 0..1)") from None
    stag = getattr(n, "stagger_off", None)
    if stag is None:
        stag = getattr(n.up, "stagger_off", 0) if n.up is not None else 0
    dv = _get(n, "delay")  # the (inherited) delay property, as in the attribute path: enter / loop / once start later
    stag += ms_of(dv, n, n.props["delay"][1], "delay") if dv else 0
    seen, nkeys = {}, 0
    for item in _top_split(val):
        toks = item.split()
        if not toks or toks[0] == "none":
            continue
        name, rest = toks[0], toks[1:]
        defs = _track_defs(sh, name)
        if defs is None:
            raise DomError(f"{where(n)}: {o}: tracks: không có @track '{name}'")
        times, phase, reps, ease = [], None, None, True
        for x in rest:
            if re.fullmatch(r"[0-9]{1,7}(?:\.[0-9]{1,3})?m?s", x):
                times.append(ms_of(x, n, o, "tracks"))
            elif x in PHASES and phase is None:
                phase = x
            elif x == "infinite" or re.fullmatch(r"[0-9]{1,3}", x) and 1 <= int(x) <= 255:
                reps = 0 if x == "infinite" else int(x)
            elif x in ("linear", "ease", "ease-in-out"):
                ease = x != "linear"
            else:
                raise DomError(f"{where(n)}: {o}: tracks: '{x}' sai (TÊN THỜI_GIAN [trễ] [enter|exit|loop|once] "
                               "[N|infinite] [linear|ease])")
        if not 1 <= len(times) <= 2 or times[0] == 0:
            raise DomError(f"{where(n)}: {o}: tracks '{item.strip()}': cần thời gian > 0 và tối đa một trễ")
        phase = phase or "loop"
        reps = (0 if phase == "loop" else 1) if reps is None else reps
        delay = (times[1] if len(times) == 2 else 0) + (stag if phase != "exit" else 0)  # stag: delay + stagger
        for t in defs:
            if (t["prop"], phase) in seen:
                raise DomError(f"{where(n)}: {o}: hai track cùng thuộc tính {t['prop']} cùng pha {phase} "
                               f"({seen[(t['prop'], phase)]}, {name})")
            seen[(t["prop"], phase)] = name
            vals = [(pm, _track_value(t["prop"], raw, n, env, box, alpha,
                                      f"{o}: @track {name} ({t['w']} dòng {t['line']})")) for pm, raw in t["keys"]]
            keys = [(pm, v) for pm, (v, _) in vals]
            rel = t["relative"]
            if rel and n.tag == "area" and t["prop"] in ("x", "y"):  # absolute, so prepare.py carries it down to the
                off = box[0] if t["prop"] == "x" else box[1]          # area's content like an @keyframes move
                keys, rel = [(pm, v + off) for pm, v in keys], False
            nkeys += len(keys)
            d = dict(prop=t["prop"], keys=keys, dur_ms=times[0], delay_ms=delay, phase=phase, repeat=reps, ease=ease,
                     relative=rel, line=t["line"], name=name, origin=o)
            if t["prop"] == "color":  # per key: the role token it names (var(--accent)), so THEMES can follow it
                d["tokens"] = [_key_token(raw) for _, raw in t["keys"]]
            if hasattr(n, "split_of") and any(pc is not None for _, (_, pc) in vals):  # a text-split piece: its own box
                d["pct"] = [pc for _, (_, pc) in vals]  # is the baker's; 'N%' keys are measured on the line's box here
            n.tracks.append(d)
    if nkeys > MAX_KEYS:
        raise DomError(f"{where(n)}: {o}: {nkeys} khoá > {MAX_KEYS} mỗi phần tử")


FX_VALUE = re.compile(r"-?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)(?:px|%|ms|s)?|#[0-9A-Fa-f]{3,8}|[a-z][a-z0-9-]*")


def _fx_of(n):
    """n.fx from the element's own effect / fx-background / fx-border (see the module docstring)."""
    n.fx = {"effect": [], "background": [], "border": []}
    for prop, kind in FX_PROPS.items():
        if prop in n.own:
            raw, o = n.raw[prop]
            n.fx[kind] = _fx_calls(prop, raw, n, o, 0)


def _fx_calls(prop, raw, n, o, depth):
    """'name(arg, key value, …), name, …' -> [{name, args, named, tokens, named_tokens, line, origin}]; an item that is
    one var() is resolved and read again (its tokens are then None); 'none' alone: no call."""
    items = _top_split(raw)
    if len(items) == 1 and items[0].strip() == "none":
        return []
    out = []
    for item in items:
        st = item.strip()
        if VAR.fullmatch(st) and depth < 8:  # the call(s) come from a variable
            out += _fx_calls(prop, _vars(st, n.env, n, o, 0), n, o, depth + 1)
            continue
        m = re.fullmatch(r"([a-z][a-z0-9-]*(?:/[a-z0-9][a-z0-9-]*(?:@[0-9]+\.[0-9]+\.[0-9]+)?)?)(?:\s*\((.*)\))?", st,
                         re.S)
        if m and "/" in m.group(1) and m.group(1).split("/")[0] not in DEFF_KINDS:
            raise DomError(f"{where(n)}: {o}: {prop}: '{m.group(1)}': loại '{m.group(1).split('/')[0]}' không có "
                           f"({'|'.join(DEFF_KINDS)})")
        if m and m.group(2) is not None and not _balanced(m.group(2)):
            m = None  # 'a(b)(c)': the body between the outer parentheses must be balanced
        if not m or m.group(1) in ("var", "calc"):
            raise DomError(f"{where(n)}: {o}: {prop}: '{st[:40]}' sai (tên hoặc tên(đối, khoá giá_trị, …), cách nhau "
                           "bằng dấu phẩy)")
        name, body = m.group(1), m.group(2)
        call = dict(name=name, args=[], named={}, tokens=[], named_tokens={}, line=n.line, origin=o)
        for a in _top_split(body) if body is not None and body.strip() else []:
            a = a.strip()
            km = re.fullmatch(r"([a-z][a-z0-9_-]*)\s+(\S.*)", a, re.S)
            key, val = (km.group(1), km.group(2)) if km else (None, a)
            if not val:
                raise DomError(f"{where(n)}: {o}: {prop}: {name}(…): đối số rỗng")
            v = subst(val, n.env, n, f"{o}: {prop} {name}").strip()
            if not FX_VALUE.fullmatch(v):
                raise DomError(f"{where(n)}: {o}: {prop}: {name}(…): đối số '{val}' -> '{v}' sai (số, độ dài px/%, "
                               "thời gian ms/s, màu #…, từ khoá)")
            if key is None:
                call["args"].append(v)
                call["tokens"].append(_arg_token(val))
            elif key in call["named"]:
                raise DomError(f"{where(n)}: {o}: {prop}: {name}(…): '{key}' hai lần")
            else:
                call["named"][key], call["named_tokens"][key] = v, _arg_token(val)
        out.append(call)
    return out


def _balanced(text):
    depth = 0
    for ch in text:
        depth += {"(": 1, ")": -1}.get(ch, 0)
        if depth < 0:
            return False
    return depth == 0


def _arg_token(raw):
    """The role token an argument is written as (var(--accent), var(--bg-gen, …)), else None."""
    m = KEY_TOKEN.fullmatch(raw)
    return m.group(1) if m and m.group(1) in ROLE_TOKENS else None


def _fx_tokens_only(bn, on, kind):
    """The calls of one fx kind differ between the default theme (bn) and another (on) only in arguments written as
    a role token: same names, same argument count and keys."""
    a, b = bn.fx[kind], on.fx[kind]
    if len(a) != len(b):
        return False
    for x, y in zip(a, b):
        if x["name"] != y["name"] or len(x["args"]) != len(y["args"]) or set(x["named"]) != set(y["named"]):
            return False
        if any(u != v and t is None for u, v, t in zip(x["args"], y["args"], x["tokens"])):
            return False
        if any(x["named"][k] != y["named"][k] and x["named_tokens"][k] is None for k in x["named"]):
            return False
    return True


KEY_TOKEN = re.compile(r"\s*var\(\s*(--[A-Za-z0-9_-]+)\s*(?:,.*)?\)\s*")


def _key_token(raw):
    """The role token a colour key is written as (var(--accent) or var(--accent, fallback)), else None."""
    m = KEY_TOKEN.fullmatch(raw)
    return m.group(1) if m and m.group(1)[2:] in ROLE_COLORS else None


def _track_defs(sh, name):
    """The track definitions a name in 'tracks:' stands for: a scene @keyframes (one track per property, docs/09 9:
    @keyframes is shorthand for @track; it wins over a package track of the same name, as it redefines a shipped
    animation), an @track, or None."""
    if name in sh.kf_at:
        return _kf_tracks(sh, name)
    t = sh.tracks.get(name)
    return None if t is None else [t]


KF_ORDER = ("x", "y", "alpha", "color")


def _kf_tracks(sh, name):
    """@keyframes NAME (as prepare.py parsed it) -> one @track per property: opacity -> alpha (0..255, rounded like
    prepare.py), color -> color, left / translateX -> x, top / translateY -> y (relative offsets, as @keyframes moves
    are). A missing 0% / 100% is the element's own value (x/y 0, alpha 100%); colour needs both."""
    ln, w, _ = sh.kf_at[name]
    at = f"{w} dòng {ln}: @keyframes {name}"
    props = {}
    for pm, decls in sh.kfs[name]:
        for k, v in decls.items():
            vals = []
            if k == "opacity":
                try:
                    vals = [("alpha", str(max(0, min(255, round(float(v) * 255)))))]
                except (ValueError, OverflowError):
                    raise DomError(f"{at}: opacity '{v}' sai") from None
            elif k == "color":
                vals = [("color", v)]
            elif k in ("left", "top"):
                vals = [("x" if k == "left" else "y", v)]
            elif k == "transform":
                m = re.fullmatch(r"(translate|translatex|translatey)\(([^()]*)\)", v.strip().lower())
                args = [x.strip() for x in m.group(2).split(",") if x.strip()] if m else []
                if m and m.group(1) == "translate" and len(args) in (1, 2):
                    vals = [("x", args[0])] + ([("y", args[1])] if len(args) == 2 else [])
                elif m and m.group(1) != "translate" and len(args) == 1:
                    vals = [("x" if m.group(1) == "translatex" else "y", args[0])]
            if not vals:
                raise DomError(f"{at}: '{k}: {v}' chưa có trong @track (opacity, color, left, top, translate)")
            for prop, raw in vals:
                props.setdefault(prop, {})[pm] = raw
    out = []
    for prop in KF_ORDER:
        if prop not in props:
            continue
        keys = props[prop]
        for end in (0, 1000):
            if end not in keys:
                if prop == "color":
                    raise DomError(f"{at}: color cần khoá 0% và 100% khi chạy như @track")
                keys[end] = "100%" if prop == "alpha" else "0"
        out.append(dict(prop=prop, keys=sorted(keys.items()), relative=prop in ("x", "y"), line=ln, w=w))
    return out


def _deff_boxes(n, W, H):
    """d.abs of the <deff> children of n: the box of n (an area its rect, content its text box, a template the panel)
    placed like a stack child by top/left/right/bottom/width/height (none: the whole box). Left unset when n's box
    is not known here (an area written with a 'mod' rect)."""
    if not getattr(n, "deffs", None):
        return
    pb = (0, 0, W, H) if n.tag == "template" else _box_of(n)
    for d in n.deffs:
        if pb[2] or pb[3] or n.tag == "template":
            x, w = _axis(d, "left", "right", "width", pb[2], "start")
            y, h = _axis(d, "top", "bottom", "height", pb[3], "start")
            d.abs = (pb[0] + x, pb[1] + y, w, h)


def _box_of(n):
    """The element's laid-out box (x, y, w, h) on the panel as prepare.py will place it: an area its rect, a <deff> its
    own box (_deff_boxes), anything else the content box of its area (padding off). A text-split piece gets the whole
    line's box, not its own (css.py cannot measure pieces: see 'pct'). (0, 0, 0, 0) if unknown."""
    if n.tag in ("area", "deff") and hasattr(n, "abs"):
        return n.abs
    if n.tag == "area":
        return (0, 0, 0, 0)
    a = n.up
    while a is not None and a.tag != "area":
        a = a.up
    if a is None or not hasattr(a, "abs"):
        return (0, 0, 0, 0)
    x, y, w, h = a.abs
    pt, pr, pb, pl = getattr(a, "pad", (0, 0, 0, 0))
    return (x + pl, y + pt, w - pl - pr, h - pt - pb)


# ------------------------------------------------------------------ role themes (docs/09 section 6)

ROLE_TOKENS = ("--bg", "--bg-alt", "--ink", "--ink-soft", "--accent", "--offer", "--line", "--bg-gen", "--fx")
ROLE_COLORS = ("bg", "bg-alt", "ink", "ink-soft", "accent", "offer", "line")  # text-accent, bg-bg-alt, border-line …
THEME_META = ("mood", "when", "env")
THEMEABLE = ("color", "background", "border-color", "opacity")  # what may differ between themes (docs/09 6.3)
HEX = re.compile(r"#[0-9A-Fa-f]{3,8}(?![0-9A-Za-z_-])")


def _named_theme(sh, head, body, ln, w):
    m = re.fullmatch(r"@theme\s+([A-Za-z][A-Za-z0-9_-]*)(?:\s+extends\s+([A-Za-z][A-Za-z0-9_-]*))?", head)
    if not m:
        raise DomError(f"{w} dòng {ln}: '{head}' sai; viết @theme TÊN {{ … }} hoặc @theme TÊN extends KHÁC {{ … }}")
    meta, tokens = {}, {}
    for k, v, l2 in _decls(body, ln, w):
        if k in THEME_META:
            v = v[1:-1] if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'" else v
            if k == "env" and v not in ("indoor", "outdoor", "both"):
                raise DomError(f"{w} dòng {l2}: @theme {m.group(1)}: env indoor|outdoor|both")
            meta[k] = v
        elif k.startswith("--"):
            tokens[k] = v
        else:
            raise DomError(f"{w} dòng {l2}: @theme {m.group(1)}: '{k}' không phải token (--tên) hay {', '.join(THEME_META)}; "
                           "theme chỉ đổi token, không đổi thuộc tính")
    sh.named.append(dict(name=m.group(1), extends=m.group(2), meta=meta, own=tokens, line=ln, w=w))


def _theme_chain(named):
    """extends resolved, every theme complete (the nine role tokens) -> the same list with 'tokens' filled."""
    by = {}
    for t in named:
        if t["name"] in by:
            o = by[t["name"]]
            raise DomError(f"{t['w']} dòng {t['line']}: @theme {t['name']} trùng tên với {o['w']} dòng {o['line']}")
        by[t["name"]] = t

    def full(t, seen):
        if t["name"] in seen:
            raise DomError(f"{t['w']} dòng {t['line']}: @theme {t['name']}: extends vòng ({' -> '.join(seen)})")
        if t["extends"] is None:
            return dict(t["own"])
        if t["extends"] not in by:
            raise DomError(f"{t['w']} dòng {t['line']}: @theme {t['name']} extends {t['extends']}: không có theme đó")
        return dict(full(by[t["extends"]], seen + [t["name"]]), **t["own"])
    for t in named:
        t["tokens"] = full(t, [])
        miss = [k for k in ROLE_TOKENS if k not in t["tokens"]]
        if miss:
            raise DomError(f"{t['w']} dòng {t['line']}: @theme {t['name']} thiếu {', '.join(miss)} "
                           "(khai đủ chín token hoặc extends một theme đủ)")
    return named


def _no_hex(text, at):
    m = HEX.search(text)
    if m:
        raise DomError(f"{at}: mã màu '{m.group(0)}' khi scene có theme theo vai: màu đi qua token "
                       "(var(--accent), text-ink, bg-bg …), mã màu chỉ viết trong @theme")


def _rule(sh, head, body, ln, w, media):
    if head.startswith("@"):
        raise DomError(f"{w} dòng {ln}: '{head}' không lồng được")
    decls = _decls(body, ln, w)
    for s in head.split(","):
        sel, spec = _selector(s.strip(), ln, w)
        sh.order += 1
        sh.rules.append(dict(sel=sel, spec=spec, order=sh.order, decls=decls, media=media, line=ln, w=w))


def _compound_ok(c, n):
    tag, classes, eid, pseudo = c
    return (tag is None or tag == n.tag) and (eid is None or n.attrs.get("id") == eid) and classes <= n.classes \
        and all(_pos_ok(p, n) for p in pseudo)


def _pos_ok(p, n):
    """:first-child / :last-child / :nth-child(a n + b) against n's place among its parent's elements as written
    (elements hidden at this panel size still count, as in CSS)."""
    pos = getattr(n, "idx", 0) + 1
    if p == "last":
        return pos == getattr(n, "nsib", 1)
    a, b = p
    if a == 0:
        return pos == b
    return (pos - b) % a == 0 and (pos - b) // a >= 0


def matches(sel, n):
    if not _compound_ok(sel[-1], n):
        return False
    if len(sel) == 1:
        return True
    a = n.up
    while a is not None:
        if _compound_ok(sel[0], a):
            return True
        a = a.up
    return False


# ------------------------------------------------------------------ calc() (docs/09 section 4)

CALC_TOK = re.compile(r"\s*(?:(calc\(|[()*/+-])|([0-9]+(?:\.[0-9]+)?)(px|ms|%)?)")


def calc_all(v, n, origin):
    """Every calc(...) in v -> its value rounded down to a whole pixel (or ms, or %). + - * / over numbers with an
    optional unit (px is the default, so 2 and 2px add up), after var() has been substituted."""
    while True:
        i = v.find("calc(")
        if i < 0:
            return v
        depth = 0
        for j in range(i + 4, len(v)):
            depth += {"(": 1, ")": -1}.get(v[j], 0)
            if depth == 0:
                break
        else:
            raise DomError(f"{where(n)}: {origin}: calc() thiếu ')'")
        try:
            val, unit = _calc(v[i + 5:j])
        except ValueError as ex:
            raise DomError(f"{where(n)}: {origin}: {v[i:j + 1]}: {ex}") from None
        k = math.floor(val)
        v = v[:i] + str(k) + {"%": "%", "ms": "ms"}.get(unit, "") + v[j + 1:]


def _calc(text):
    toks, i = [], 0
    while i < len(text):
        if text[i:].strip() == "":
            break
        m = CALC_TOK.match(text, i)
        if not m:
            raise ValueError(f"không hiểu '{text[i:].strip()[:12]}'")
        toks.append(("(" if m.group(1) == "calc(" else m.group(1)) if m.group(1) else
                    (Fraction(m.group(2)), None if m.group(3) in (None, "px") else m.group(3)))
        i = m.end()
    pos, depth = [0], [0]  # depth: nested '(' and unary '-' (64 at most: no recursion limit on user text)

    def peek():
        return toks[pos[0]] if pos[0] < len(toks) else None

    def take():
        pos[0] += 1
        return toks[pos[0] - 1]

    def atom():
        t = take() if peek() is not None else None
        if t in ("(", "-"):
            depth[0] += 1
            if depth[0] > 64:
                raise ValueError("lồng quá 64 tầng")
        if t == "(":
            r = expr()
            if peek() != ")":
                raise ValueError("thiếu ')'")
            take()
            depth[0] -= 1
            return r
        if t == "-":
            r = atom()
            depth[0] -= 1
            return -r[0], r[1]
        if isinstance(t, tuple):
            return t
        raise ValueError("thiếu số")

    def term():
        a = atom()
        while peek() in ("*", "/"):
            op = take()
            b = atom()
            if op == "*":
                if a[1] and b[1]:
                    raise ValueError("nhân hai giá trị có đơn vị")
                a = (a[0] * b[0], a[1] or b[1])
            else:
                if b[1]:
                    raise ValueError("chia cho giá trị có đơn vị")
                if b[0] == 0:
                    raise ValueError("chia cho 0")
                a = (a[0] / b[0], a[1])
        return a

    def expr():
        a = term()
        while peek() in ("+", "-"):
            op = take()
            b = term()
            if a[1] != b[1]:
                raise ValueError(f"{a[1] or 'px'} {op} {b[1] or 'px'}: đơn vị khác nhau")
            a = (a[0] + b[0] if op == "+" else a[0] - b[0], a[1])
        return a

    r = expr()
    if peek() is not None:
        raise ValueError("thừa phần sau biểu thức")
    return r


# ------------------------------------------------------------------ cascade

def split_variants(tok):
    parts, depth, cur = [], 0, ""
    for ch in tok:
        depth += {"[": 1, "]": -1}.get(ch, 0)
        if ch == ":" and depth == 0:
            parts.append(cur)
            cur = ""
        else:
            cur += ch
    return parts, cur


# Frames K1..K7 (docs/09 8.1): nominal width:height of each, widest first. A panel falls in the frame whose ratio is
# nearest on a log scale: between frames a and b (a wider) the boundary is the geometric mean, i.e. the panel is in a
# when (W/H)^2 >= a*b. Exact integer arithmetic; a panel exactly on a boundary goes to the wider frame.
FRAMES = (Fraction(6), Fraction(4), Fraction(3), Fraction(2), Fraction(1), Fraction(1, 2), Fraction(1, 3))
# Height tiers h1..h5 (docs/09 8): h1 H < 32 (the 16 px tier), h2 32 <= H < 64, h3 64 <= H < 96, h4 96 <= H < 128,
# h5 H >= 128. Each panel is in exactly one tier.
HTIERS = (32, 64, 96, 128)


def frame_of(W, H):
    """K number (1..7) of a W x H panel."""
    r2 = Fraction(W, H) ** 2
    for i in range(len(FRAMES) - 1):
        if r2 >= FRAMES[i] * FRAMES[i + 1]:
            return i + 1
    return len(FRAMES)


def htier_of(H):
    """h tier (1..5) of a panel H px tall."""
    return 1 + sum(H >= t for t in HTIERS)


def bp_ok(name, theme, W, H):
    """Variant prefix -> (applies, rank) or None if unknown."""
    if re.fullmatch(r"k[1-7]", name):
        return frame_of(W, H) == int(name[1]), 1
    if re.fullmatch(r"h[1-5]", name):
        return htier_of(H) == int(name[1]), 1
    if name == "wide":
        return W >= 3 * H, 1
    if name == "tall":
        return H > W, 1
    v = theme.get("--bp-" + name)
    if v is None:
        return None
    m = re.fullmatch(r"([0-9]{1,5})(?:x([0-9]{1,5}))?", v.strip())
    if not m:
        return None
    mw, mh = int(m.group(1)), int(m.group(2) or 0)
    return W >= mw and H >= mh, mw + mh


def expand(tok, n, sh, W, H, origin):
    """One class token / @apply item -> (decls, rank) for this panel size; [] if a variant does not hold."""
    theme = sh.theme
    pre, name = split_variants(tok)
    w = where(n)
    rank, phase = 0, None
    for i, p in enumerate(pre):
        if p in ("in", "out"):
            if i != len(pre) - 1:
                raise DomError(f"{w}: {origin} '{tok}': {p}: phải là tiền tố cuối")
            phase = p
            continue
        r = bp_ok(p, theme, W, H)
        if r is None:
            raise DomError(f"{w}: {origin} '{tok}': tiền tố '{p}:' không có ({hint(p + ':', sh)})")
        if not r[0]:
            return [], (0, 0)
        rank += r[1]
    alias = None
    if phase and _has_utility(sh, f"{phase}-{name}"):  # a package (lumix/motion-css) defines it: in:X = in-X
        name, phase = f"{phase}-{name}", None
        alias = f"class '{tok}'" if origin == "class" else f"{origin} {tok}"
    if phase:
        if name not in FXS + ("none",):
            raise DomError(f"{w}: {origin} '{tok}': sau {phase}: là tên hiệu ứng ({', '.join(FXS)})")
        return [("enter" if phase == "in" else "exit", name)], (len(pre), rank)
    if name in NOT_YET:
        raise DomError(f"{w}: {origin} '{tok}': runtime có {NOT_YET[name]} nhưng .pdom 2.0 chưa có bản ghi cho nó "
                       "(cần thêm kind, docs/08 mục 5)")
    d, miss = sheet_utility(name, n, sh, f"{origin} '{tok}'")
    if d is not None and alias and n.tag == "area":  # checked in _apply: in:/out: plays on content only
        if not hasattr(n, "fx_alias"):
            n.fx_alias = []
        n.fx_alias.append((alias, [k for k, _ in d if k.startswith("--")]))
    if d is None:
        d = utility(name, theme, sh.kfs)
    if d is None and miss:
        u, arg = miss
        raise DomError(f"{w}: {origin} '{tok}' không có ({hint(name, sh)}); @utility {u['name']} ({u['w']} dòng "
                       f"{u['line']}) nhận {', '.join(u['types'])}, '{arg}' sai kiểu")
    if d is None:
        raise DomError(f"{w}: {origin} '{tok}' không có ({hint(name, sh)})")
    return d, (len(pre), rank)


def edits(a, b):
    """Levenshtein distance."""
    row = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        prev, row[0] = row[0], i
        for j, cb in enumerate(b, 1):
            prev, row[j] = row[j], min(row[j] + 1, row[j - 1] + 1, prev + (ca != cb))
    return row[-1]


def hint(name, sh):
    """The nearest valid name (fewest edits, first on a tie), if it is within half the length."""
    best = min(examples(sh), key=lambda e: edits(name, e))
    return f"gần nhất: '{best}'" if edits(name, best) <= len(name) // 2 else "xem docs/08_css_framework.md"


def _expand_decls(decls, n, sh, W, H, origin):
    out = []
    for k, v, ln in decls:
        if k == "@apply":
            for t in v:
                ds, _ = expand(t, n, sh, W, H, f"{origin} dòng {ln} @apply")
                out += [(a, b, f"{origin} dòng {ln} @apply {t}") for a, b in ds]
        else:
            out += [(a, b, f"{origin} dòng {ln}") for a, b in longhand(k, v, n, f"{origin} dòng {ln}")]
    return out


def longhand(k, v, n, origin):
    """A declaration as written -> [(prop, value)] in the internal vocabulary (shorthands split)."""
    if k.startswith("--"):
        return [(k, v)]
    if k == "padding" or k == "inset":
        vs = v.split()
        if not 1 <= len(vs) <= 4:
            raise DomError(f"{where(n)}: {origin}: {k} cần 1..4 giá trị")
        t, r, b, l = (vs * 4)[:4] if len(vs) == 1 else (vs[0], vs[1], vs[0], vs[1]) if len(vs) == 2 else \
            (vs[0], vs[1], vs[2], vs[1]) if len(vs) == 3 else vs
        names = ("top", "right", "bottom", "left") if k == "inset" else \
            ("padding-top", "padding-right", "padding-bottom", "padding-left")
        return list(zip(names, (t, r, b, l)))
    if k == "border":
        m = re.fullmatch(r"([0-9]+)px\s+([a-z]+)\s+(\S+)(?:\s+([0-9]+))?", v)
        if not m:
            raise DomError(f"{where(n)}: {origin}: border cần 'Npx kiểu màu [speed]'")
        out = [("border-width", m.group(1)), ("border-style", m.group(2)), ("border-color", m.group(3))]
        return out + ([("border-speed", m.group(4))] if m.group(4) else [])
    if k in SCROLL:
        return [(SCROLL[k], v)]
    if k not in KNOWN:
        raise DomError(f"{where(n)}: {origin}: CSS '{k}' chưa có trong tập con")
    return [(k, v)]


VAR = re.compile(r"var\(\s*(--[A-Za-z0-9_-]+)\s*(?:,\s*((?:[^()]|\((?:[^()]|\([^()]*\))*\))*))?\)")  # fallback: 2 levels of ()


MOD = re.compile(r"(?<![\w.])(-?[0-9]+(?:\.[0-9]+)?)mod\b")
# 'mod' (docs/09 4): one 64x32 module, 64 px along x, 32 px along y. Which axis each length property is on; gap
# follows its container's direction (col: y, otherwise x).
MOD_X = {"width", "left", "right", "padding-left", "padding-right", "marquee-gap"}
MOD_Y = {"height", "top", "bottom", "padding-top", "padding-bottom"}


def subst(v, env, n, origin, mod=None):
    """var() (8 levels of nesting at most, any number side by side), then the mod unit (mod = px per module on this
    property's axis, None: not a length), then calc()."""
    v = _vars(v, env, n, origin, 0)
    if "mod" in v and MOD.search(v):
        if mod is None:
            raise DomError(f"{where(n)}: {origin}: đơn vị mod chỉ dùng cho độ dài (rộng, cao, vị trí, đệm, gap)")
        v = MOD.sub(lambda m: str(math.floor(Fraction(m.group(1)) * mod)), v)
    return calc_all(v, n, origin) if "calc(" in v else v


def _vars(v, env, n, origin, depth):
    while True:
        m = VAR.search(v)
        if not m:
            return v
        if m.group(1) in env:
            rep = env[m.group(1)]
        elif m.group(2) is not None:
            rep = m.group(2).strip()
        else:
            raise DomError(f"{where(n)}: {origin}: {m.group(1)} chưa khai báo")
        if VAR.search(rep):
            if depth >= 7:
                raise DomError(f"{where(n)}: {origin}: var() lồng quá 8 tầng")
            rep = _vars(rep, env, n, origin, depth + 1)
        v = v[:m.start()] + rep + v[m.end():]


def cascade(n, sheet, theme, W, H):
    """Own computed declarations of n: {prop: (value, origin)} (rules by specificity/order, utilities, inline)."""
    cands = []  # (layer, key, decls)
    for r in sheet.rules:
        if media_ok(r["media"], W, H) and matches(r["sel"], n):
            ds = _expand_decls(r["decls"], n, sheet, W, H, r['w'])
            cands.append((1, (r["spec"], r["order"]), ds))
    for i, tok in enumerate(n.attrs.get("class", "").split()):
        if sheet.named:
            _no_hex(tok, f"{where(n)}: class '{tok}'")
        if tok in sheet.classes:
            continue  # a component / user class: its rules matched above
        ds, rank = expand(tok, n, sheet, W, H, "class")
        cands.append((2, (rank, i), [(a, b, f"class '{tok}'") for a, b in ds]))
    if n.attrs.get("style", "").strip():
        if sheet.named:
            _no_hex(n.attrs["style"], f"{where(n)}: style")
        decls = []
        for d in n.attrs["style"].split(";"):
            if d.strip():
                if ":" not in d:
                    raise DomError(f"{where(n)}: style '{d.strip()}' sai")
                k, v = d.split(":", 1)
                decls += [(a, b, "style") for a, b in longhand(k.strip().lower(), v.strip(), n, "style")]
        cands.append((3, (), decls))
    out = {}
    for _, _, ds in sorted(cands, key=lambda c: (c[0], c[1])):
        for k, v, o in ds:
            out[k] = (v, o)
    return out


# ------------------------------------------------------------------ resolve

class Ctx:
    def __init__(self, W, H):
        self.W, self.H, self.warn, self.removed = W, H, [], []


def prepare_tree(root):
    """Parent links, class sets, place among the parent's elements (idx from 0, nsib) (once per parse)."""
    def go(n, up, idx, nsib):
        n.up, n.idx, n.nsib = up, idx, nsib
        n.classes = set(n.attrs.get("class", "").split())
        sib = sorted(n.kids + n.deffs, key=lambda k: k.off) if getattr(n, "deffs", None) else n.kids
        for i, k in enumerate(sib):  # <deff> children (prepare.py keeps them on n.deffs) count as siblings
            go(k, n, i, len(sib))
    go(root, None, 0, 1)


# ------------------------------------------------------------------ packages (docs/09 section 7)

HERE = os.path.dirname(os.path.abspath(__file__))
# A scene that writes no @use gets this package, so that scenes written for docs/08 keep working unchanged during the
# move to packages. TRANSITIONAL: it will be removed (a scene will have to write @use "lumix/base@X.Y.Z").
IMPLICIT_USE = "lumix/base"


def package_dirs(extra=None):
    """Where packages are looked up, first hit wins: the `packages` argument of resolve() (a path or a list), then
    $LUMIX_PACKAGES (os.pathsep-separated), then packages/ next to this file, then the library repo
    $LUMIX_ROOT/lumix.dom-lib/packages and ../../lumix.dom-lib/packages (sibling of lumix.css-framework or
    lumix.compiler-runtime). Packages live only in lumix.dom-lib."""
    dirs = [extra] if isinstance(extra, str) else list(extra or [])
    dirs += [d for d in os.environ.get("LUMIX_PACKAGES", "").split(os.pathsep) if d]
    dirs.append(os.path.join(HERE, "packages"))
    if os.environ.get("LUMIX_ROOT"):
        dirs.append(os.path.join(os.environ["LUMIX_ROOT"], "lumix.dom-lib", "packages"))
    dirs.append(os.path.join(HERE, "..", "..", "lumix.dom-lib", "packages"))
    out = []
    for d in dirs:
        d = os.path.normpath(os.path.abspath(d))
        if os.path.isdir(d) and d not in out:
            out.append(d)
    return out


_PKG_CACHE = {}  # index.dcss path -> (mtime, lumix.json, text)


def _mtime(path):
    try:
        return os.path.getmtime(path)
    except OSError:
        return None


def _read_package(name, dirs):
    """(lumix.json as a dict, entry text) of a package, None if no directory has it, or the reason (a str) when its
    files cannot be read. A package without CSS (no "entry" in lumix.json and no index.dcss: a script-only library
    package) is an empty stylesheet; an "entry" that lumix.json names must exist."""
    for d in dirs:
        meta_p = os.path.join(d, *name.split("/"), "lumix.json")
        if os.path.isfile(meta_p):
            hit = _PKG_CACHE.get(meta_p)  # (lumix.json mtime, entry path, entry mtime, meta, text)
            if hit is None or hit[0] != _mtime(meta_p) or hit[2] != _mtime(hit[1]):
                meta_t = _mtime(meta_p)
                try:
                    with open(meta_p, encoding="utf-8") as f:
                        meta = json.load(f)
                except (OSError, ValueError):
                    meta = None
                if not isinstance(meta, dict):
                    return "lumix.json của gói không đọc được (cần một đối tượng JSON)"
                named = isinstance(meta.get("entry"), str)
                entry = meta["entry"] if named else "index.dcss"
                ep = os.path.join(os.path.dirname(meta_p), entry)
                if not named and not os.path.exists(ep):
                    hit = _PKG_CACHE[meta_p] = (meta_t, ep, None, meta, "")
                else:
                    try:
                        et = _mtime(ep)
                        with open(ep, encoding="utf-8") as f:
                            hit = _PKG_CACHE[meta_p] = (meta_t, ep, et, meta, f.read())
                    except (OSError, ValueError):
                        return f"không đọc được tệp '{entry}' của gói"
            return hit[3], hit[4]
    return None


def _loader(user_uses):
    """State of one build_sheet's package loading: loaded (name, prefix) pairs, each package's first load (version,
    line, prefix, its own utility names) and the prefix the scene gives each package it names in @use."""
    explicit = {}
    for name, _, prefix, _, _ in user_uses:
        explicit.setdefault(name, prefix)
    return dict(keys=set(), pkgs={}, explicit=explicit)


_DEFF_HINT = "; hiệu ứng native (.deff, docs/11) không dùng @use: viết <deff src=\"{0}@X.Y.Z\"/> hoặc effect: {0}"


def _load_package(pk, use, keyframes, dirs, ld, depth=0):
    """Loads one @use (name, version, prefix, line, where) and the packages it uses into pk.
    One version of a package per scene: asking for another version of a package already loaded is an error naming
    both lines (the same version again is fine). lumix.json "requires": loaded first, under the prefix the scene gives
    that package in its own @use (none if it does not name it), so a requirement never loads a second, unprefixed copy;
    the requiring package's @apply of the required package's utilities follow that prefix."""
    name, ver, prefix, ln, w = use
    first = ld["pkgs"].get(name)
    if first is not None and ver is not None and first["version"] != ver:
        raise DomError(f"{w} dòng {ln}: @use \"{name}@{ver}\": gói {name} đã nạp bản {first['version']} ({first['w']} "
                       f"dòng {first['ln']}); một scene chỉ dùng một bản của một gói")
    if (name, prefix) in ld["keys"]:
        return
    ld["keys"].add((name, prefix))
    if depth > 8:
        raise DomError(f"{w} dòng {ln}: @use \"{name}\": gói dùng lồng quá 8 tầng")
    got = _read_package(name, dirs)
    if got is None:
        where_ = ", ".join(dirs) or "không có thư mục packages nào"
        raise DomError(f"{w} dòng {ln}: @use \"{name}\": không thấy gói (tìm trong: {where_}; đặt LUMIX_PACKAGES)"
                       + (_DEFF_HINT.format(name) if name.split("/")[0] in DEFF_KINDS else ""))
    if isinstance(got, str):
        raise DomError(f"{w} dòng {ln}: @use \"{name}\": {got}")
    meta, text = got
    if meta.get("type") == "deff":
        raise DomError(f"{w} dòng {ln}: @use \"{name}\": gói là hiệu ứng native (type deff)" + _DEFF_HINT.format(name))
    if meta.get("name") != name:
        raise DomError(f"{w} dòng {ln}: @use \"{name}\": lumix.json của gói ghi tên '{meta.get('name')}'")
    if ver is not None and meta.get("version") != ver:
        raise DomError(f"{w} dòng {ln}: @use \"{name}@{ver}\": gói có bản {meta.get('version')}, không phải {ver}")
    rec = ld["pkgs"].setdefault(name, dict(version=meta.get("version"), ln=ln, w=w, prefix=prefix, utils=set(), wild=[]))
    req = meta.get("requires", {})
    req = req if isinstance(req, dict) else {}
    for rn, rv in req.items():  # lumix.json "requires": loaded first, same check
        _load_package(pk, (rn, rv, ld["explicit"].get(rn), ln, f"{w} (gói {name} cần)"), keyframes, dirs, ld,
                      depth + 1)
    ps = Sheet()
    pw = f"gói {name}"
    parse_sheet(ps, text, 1, pw, keyframes)
    if rec["prefix"] == prefix:
        rec["utils"], rec["wild"] = set(ps.utils), [x["prefix"] for x in ps.wild]
    for u in ps.uses:
        _load_package(pk, u, keyframes, dirs, ld, depth + 1)
    deps = [ld["pkgs"][rn] for rn in req if rn in ld["pkgs"] and ld["pkgs"][rn]["prefix"]]
    if prefix or deps:  # @use "..." as p: utilities become p-name; @apply follows them (own and required packages)
        own = lambda t: t in ps.utils or any(t.startswith(x["prefix"]) and len(t) > len(x["prefix"])  # noqa: E731
                                             for x in ps.wild)

        def ren(tok):
            pre, nm = split_variants(tok)
            if prefix and own(nm):
                return ":".join(pre + [f"{prefix}-{nm}"])
            for d in deps:
                if nm in d["utils"] or any(nm.startswith(x) and len(nm) > len(x) for x in d["wild"]):
                    return ":".join(pre + [f"{d['prefix']}-{nm}"])
            return tok
        for r in ps.rules:
            r["decls"] = [(k, [ren(t) for t in v], l2) if k == "@apply" else (k, v, l2) for k, v, l2 in r["decls"]]
    if prefix:
        us = list(ps.utils.values()) + ps.wild
        ps.utils, ps.wild = {}, []
        for u in us:
            u = dict(u, name=f"{prefix}-{u['name']}", prefix=f"{prefix}-{u['prefix']}")
            _add_utility(ps, u)
    for u in list(ps.utils.values()) + ps.wild:
        _add_utility(pk, u)
    for r in ps.rules:
        pk.order += 1
        pk.rules.append(dict(r, order=pk.order))
    pk.theme.update(ps.theme)
    pk.kfs.update(ps.kfs)
    for k, t in ps.tracks.items():
        if k in pk.tracks:
            raise DomError(f"{t['w']} dòng {t['line']}: @track {k} trùng tên với {pk.tracks[k]['w']}")
        pk.tracks[k] = t


def build_sheet(styles, keyframes, packages=None):
    """Core keyframes, then the packages in @use order (their rules before the scene's), then the scene's <style>."""
    fx = getattr(keyframes, "__globals__", {}).get("FX")  # prepare.py's RT_FX table, through its kf_block
    Sheet.fx_names = tuple(fx) if isinstance(fx, tuple) else RT_FX_FALLBACK
    sh = Sheet()
    parse_sheet(sh, BUILTIN, 1, "(có sẵn)", keyframes)
    user = Sheet()
    for s in styles:
        parse_sheet(user, s.text, s.line, "<style>", keyframes)
    uses = user.uses or [(IMPLICIT_USE, None, None, 1, "(mặc định: scene không có @use)")]  # see IMPLICIT_USE
    pk, dirs = Sheet(), package_dirs(packages)
    ld = _loader(user.uses)
    for u in uses:
        _load_package(pk, u, keyframes, dirs, ld)
    sh.kfs.update(pk.kfs)
    sh.kfs.update(user.kfs)  # a scene may redefine a shipped animation
    sh.tracks = dict(pk.tracks)
    for k, t in user.tracks.items():
        if k in sh.tracks:
            o = sh.tracks[k]
            raise DomError(f"{t['w']} dòng {t['line']}: @track {k} trùng tên với {o['w']} dòng {o['line']}")
        sh.tracks[k] = t
    sh.kf_at = dict(user.kf_at)  # the scene's @keyframes, usable as tracks (docs/09 9)
    if pk.fonts:
        raise DomError(f"{pk.fonts[0]['w']} dòng {pk.fonts[0]['line']}: @font-face chỉ trong <style> của scene")
    sh.fonts = user.fonts
    fams = [f["family"] for f in sh.fonts]
    for f in sh.fonts:
        if fams.count(f["family"]) > 1 or f["family"] in ("5x7", "pixel8", "pixel16", "auto"):
            raise DomError(f"{f['w']} dòng {f['line']}: @font-face '{f['family']}' trùng tên")
    sh.track_names = set(sh.tracks) | set(sh.kf_at)
    for u in list(pk.utils.values()) + pk.wild + list(user.utils.values()) + user.wild:
        _add_utility(sh, u)  # a scene @utility with a package's name: refused (docs/09 12)
    for r in user.rules:
        r["order"] += 10000
    sh.rules += pk.rules + user.rules
    sh.theme = dict(THEME, **pk.theme)
    sh.theme.update(user.theme)
    sh.base_theme = dict(sh.theme)  # unnamed @theme of core, packages, scene; a named theme's tokens go on top
    sh.named = _theme_chain(pk.named + user.named)
    if sh.named:  # docs/09 6.1: no colour codes in the scene's rules (the trigger is a named @theme, see docstring)
        for r in user.rules:
            for k, v, ln in r["decls"]:
                _no_hex(" ".join(v) if k == "@apply" else v, f"{r['w']} dòng {ln}")
        for u in list(user.utils.values()) + user.wild:
            for k, v, ln in u["decls"]:
                _no_hex(v, f"{u['w']} dòng {ln}")
        for ln, w, body in user.kf_at.values():
            _no_hex(body, f"{w} dòng {ln}")
        for tr in user.tracks.values():  # track keys: var(--token) (THEMES can follow it, see 'tokens')
            for _, raw in tr["keys"]:
                _no_hex(raw, f"{tr['w']} dòng {tr['line']}")
        sh.theme.update(sh.named[0]["tokens"])
    sh.user_rules = bool(user.rules or user.theme or user.named)
    sh.classes = {c for r in sh.rules for comp in r["sel"] for c in comp[1]}
    return sh


def num_px(v, n, origin, what):
    m = re.fullmatch(r"(-?[0-9]{1,6})(px)?", v.strip())
    if not m:
        raise DomError(f"{where(n)}: {origin}: {what} '{v}' cần số px")
    return int(m.group(1))


def ms_of(v, n, origin, what):
    """'N[.fff]ms' / 'N[.fff]s' -> whole ms (integer arithmetic: the same in every port)."""
    m = re.fullmatch(r"([0-9]{1,7})(?:\.([0-9]{1,3}))?(ms|s)", v.strip())
    if not m:
        raise DomError(f"{where(n)}: {origin}: {what} '{v}' sai")
    if m.group(3) == "ms":
        return int(m.group(1))
    return int(m.group(1)) * 1000 + int((m.group(2) or "").ljust(3, "0"))


def length(v, total, n, origin, what):
    """px, N%, a/b of the container (round down)."""
    v = v.strip()
    m = re.fullmatch(r"([0-9]{1,6})/([0-9]{1,6})", v)
    if m and int(m.group(2)):
        return total * int(m.group(1)) // int(m.group(2))
    m = re.fullmatch(r"([0-9]{1,6})%", v)
    if m:
        return total * int(m.group(1)) // 100
    return num_px(v, n, origin, what)


def resolve(root, W, H, styles, keyframes, Node, packages=None, themes=None):
    """Cascade + layout for panel W x H. Mutates the tree: classes and layout props become rect / z / hidden /
    in / out / … attributes and a plain inline style; removed elements leave the tree. packages: extra package
    directories (see package_dirs). Returns (keyframes, framework mode, warnings [(id, text)], removed nodes), for the
    default (first) named theme when the scene has named themes.
    themes: a dict to fill with the role themes (shape in the module docstring, 'Role themes'); left as {} … see
    there. The other themes are resolved on copies of the tree; root is only resolved once, for the default."""
    sh = build_sheet(styles, keyframes, packages)
    root.font_faces = sh.fonts  # prepare.py: the families font-family may name besides its pixel fonts
    pristine = copy.deepcopy(root) if sh.named and themes is not None else None
    res, snap0 = _resolve_tree(root, W, H, sh, Node, sh.named[0] if sh.named else None)
    if themes is not None:
        themes.clear()
        themes.update(default=sh.named[0]["name"] if sh.named else None, themes=[])
        for i, t in enumerate(sh.named):
            diff = {}
            if i:
                _, snap = _resolve_tree(copy.deepcopy(pristine), W, H, sh, Node, t)
                diff = _theme_diff(snap0, snap, t["name"], sh.named[0]["name"])
            themes["themes"].append(dict(name=t["name"], extends=t["extends"], line=t["line"], where=t["w"],
                                         meta=dict(t["meta"]), tokens=dict(t["tokens"]), diff=diff))
        sh.theme = dict(sh.base_theme, **sh.named[0]["tokens"]) if sh.named else sh.base_theme
    return res


CONTENT_TAGS = TEXT_TAGS + ("qr", "img", "video", "canvas")


def _resolve_tree(root, W, H, sh, Node, theme):
    """One resolve of the tree with the tokens of `theme` (a named theme or None) -> (resolve()'s tuple, snapshot)."""
    sh.theme = dict(sh.base_theme, **theme["tokens"]) if theme else dict(sh.base_theme)
    prepare_tree(root)
    ctx = Ctx(W, H)
    framework = sh.user_rules or any(n.classes for n in _walk(root))
    for prog in (k for s in root.kids if s.tag == "screen" for k in s.kids if k.tag == "program"):
        for t in prog.kids:
            if t.tag == "template":
                _props(t, {}, dict({"--w": str(W), "--h": str(H)}, **sh.theme), sh, ctx)
                _stagger(t, 0)
                _apply_all(t, Node, framework)
                _layout(t, (0, 0, W, H), ctx)
                for n in [t] + list(_walk(t)):
                    _deff_boxes(n, W, H)
                    for k in [n] + getattr(n, "deffs", []):
                        if hasattr(k, "own"):
                            _tracks_of(k, sh, ctx)
                            _fx_of(k)
    return (sh.kfs, framework, ctx.warn, ctx.removed), (_snapshot(root) if sh.named else None, ctx.removed)


def _snapshot(root):
    """Element -> (node, {prop: value} it uses, rect) after a resolve. Content uses every computed prop (inherited
    ones included); an area/template only its non-inherited ones (an inheritable prop such as color, even set on the
    area itself, is only passed on to its content, where it is compared)."""
    out, tpl = {}, 0
    for n in _walk(root):
        if not hasattr(n, "own"):
            continue  # outside the cascade (head, script) or made by _apply (a border record)
        key = n.attrs.get("id")
        if not key and n.tag == "template":  # no record of its own: keyed by its place, never reported
            key, tpl = f"<template {tpl}>", tpl + 1
        if not key:
            raise DomError(f"{where(n)}: scene có theme theo vai: mỗi phần tử cần id (bảng THEMES theo id)")
        props = {k: v for k, (v, _) in n.props.items()
                 if n.tag in CONTENT_TAGS or k not in INHERITED}
        out[key] = (n, props, n.attrs.get("rect"))
    return out


def _fx_only(bn, on, oval):
    """'tracks' differs between the default (bn) and another theme (on) only through --fx: the default's declaration
    with the other theme's --fx gives the other's value."""
    raw = getattr(bn, "raw", {}).get("tracks")
    if raw is None or getattr(on, "raw", {}).get("tracks") != raw or "--fx" not in on.env:
        return False
    try:
        return subst(raw[0], dict(bn.env, **{"--fx": on.env["--fx"]}), bn, raw[1]) == oval
    except DomError:
        return False


def _theme_diff(base, other, name, dname):
    """{id: {prop: value}} where theme `name` differs from the default; anything but THEMEABLE differing: refused,
    except 'tracks' when only --fx makes it differ (value: the element's resolved track list under that theme)."""
    (b, brm), (o, orm) = base, other
    gone = {n.attrs.get("id") for n in brm} ^ {n.attrs.get("id") for n in orm}
    if gone or set(b) != set(o):
        eid = sorted(x for x in gone | (set(b) ^ set(o)) if x)[:1] or ["?"]
        raise DomError(f"theme {name}: phần tử '{eid[0]}' có ở theme {dname} mà không có ở theme {name} (hoặc ngược "
                       "lại): theme không đổi bố cục/hiển thị")
    out = {}
    for key, (n, bp, brect) in b.items():
        on, op, orect = o[key]
        d = {}
        for k in sorted(set(bp) | set(op)):
            if bp.get(k) != op.get(k):
                if k == "tracks" and _fx_only(n, on, op.get(k)):  # docs/09 6.3: the theme's --fx track may differ
                    d[k] = [dict(x) for x in on.tracks]
                    continue
                if k in FX_PROPS and _fx_tokens_only(n, on, FX_PROPS[k]):  # canvas packages: through role tokens
                    d[k] = [dict(x) for x in on.fx[FX_PROPS[k]]]
                    continue
                if k not in THEMEABLE:
                    raise DomError(f"theme {name}: {where(n)}: '{k}' khác theme {dname} ({bp.get(k)} -> {op.get(k)}); "
                                   f"theme chỉ được đổi {', '.join(THEMEABLE)}")
                d[k] = op.get(k)
        if brect != orect:  # a parent's size changed it (that parent was refused above, unless it is outside props)
            raise DomError(f"theme {name}: {where(n)}: hộp {brect} -> {orect}: theme không đổi bố cục")
        if d and n.tag == "template":  # the scene root / a program: only its fx, under the program's id
            d = {k: v for k, v in d.items() if k in FX_PROPS}
            key = n.up.attrs.get("id", key) if d and n.up is not None else key
        if d:
            out[key] = d
    return out


def _walk(n):
    for k in n.kids:
        yield k
        yield from _walk(k)


def _props(n, inh, env, sh, ctx):
    """Computed props of n and its subtree; elements with display:none leave the tree."""
    own = cascade(n, sh, sh.theme, ctx.W, ctx.H)
    env = dict(env)
    env["--i"], env["--n"] = str(n.idx), str(n.nsib)  # place among the parent's elements (docs/09 4); a rule may override
    for k, (v, o) in own.items():
        if k.startswith("--"):
            env[k] = v
    lay = subst(own["layout"][0], env, n, own["layout"][1]) if "layout" in own else "stack"

    def unit(k):
        return 64 if k in MOD_X or k == "gap" and lay != "col" else 32 if k in MOD_Y or k == "gap" else None
    n.raw = {k: (v, o) for k, (v, o) in own.items() if not k.startswith("--")}  # as declared (themes: --fx check)
    own = {k: (subst(v, env, n, o, unit(k)), o) for k, (v, o) in own.items() if not k.startswith("--")}
    allowed = OWN.get(n.tag, TEXT if n.tag in TEXT_TAGS else set())
    for k, (v, o) in own.items():
        if n.tag == "deff" and k not in allowed:
            raise DomError(f"{where(n)}: {o}: '{k}' không dùng được cho <deff> (hiệu ứng native tự vẽ: chỉ hộp "
                           "top/left/right/bottom/width/height, z-index, opacity, mask, tracks, display, visibility)")
        if k not in allowed and k not in INHERITED:
            raise DomError(f"{where(n)}: {o}: '{k}' không dùng được cho <{n.tag}>")
    n.own, n.env = set(own), env
    n.props = {**inh, **own} if n.tag not in OWN or n.tag in ("area", "template") else own
    n.attrs.pop("class", None)
    if n.tag in TEXT_TAGS and _get(n, "text-overflow") == "scroll" and _get(n, "marquee") not in (None, "none"):
        del n.props["text-overflow"]  # scroll-direction/-gap/-speed given: the marquee steps do the scrolling
    if _get(n, "text-split", "none") != "none":
        _split(n, Node_of(n))
    keep = []
    for k in n.kids:
        if k.tag in ("area", "border", "qr", "canvas", "img", "video") + TEXT_TAGS:
            _props(k, {a: b for a, b in n.props.items() if a in INHERITED}, env, sh, ctx)
            if _get(k, "display", "block") == "none":
                ctx.removed.append(k)
                continue
            if _get(k, "display", "block") != "block":
                raise DomError(f"{where(k)}: {k.props['display'][1]}: display none|block")
        keep.append(k)
    n.kids = keep
    if getattr(n, "deffs", None):  # <deff> children: cascaded like elements, nothing inherited
        dk = []
        for d in n.deffs:
            _props(d, {}, env, sh, ctx)
            if _get(d, "display", "block") == "none":
                ctx.removed.append(d)
                continue
            if _get(d, "display", "block") != "block":
                raise DomError(f"{where(d)}: {d.props['display'][1]}: display none|block")
            dk.append(d)
        n.deffs = dk


SPLITS = ("none", "char", "word", "line")


def Node_of(n):  # noqa: N802 - the parser's node class (prepare.Node), to make nodes of the same kind
    return type(n)


def split_pieces(text, mode):
    """Static text -> [(piece, offset)] for text-split: offset = index of the piece in the text as prepare.py lays it
    out (whitespace collapsed: ' '.join(text.split())). char: every non-space character; word: every word; line: every
    non-blank line of the source text (its own whitespace collapsed)."""
    if mode == "line":
        lines = [" ".join(t.split()) for t in text.split("\n") if t.strip()]
        out, off = [], 0
        for t in lines:
            out.append((t, off))
            off += len(t) + 1
        return out
    flat = " ".join(text.split())
    if mode == "char":
        return [(c, i) for i, c in enumerate(flat) if c != " "]
    out, off = [], 0
    for t in flat.split(" ") if flat else []:
        out.append((t, off))
        off += len(t) + 1
    return out


def _split(n, Node):
    """text-split (docs/09 5): the static text of n becomes <span> children, one per piece, id '<id>.<i>', each with
    .text, .split_off (see split_pieces) and its own place (--i, --n, :nth-child). They then go through the cascade
    like any element (they inherit n's text props), so a rule can stagger them: `.t span { delay: calc(var(--i) *
    80ms) }`. n keeps its whole text (fonts and positions are measured on it); n.split = the mode.
    prepare.py has to lay the pieces out (see the module docstring: text-split hook)."""
    o = n.props["text-split"][1]
    mode = n.props["text-split"][0]
    if mode not in SPLITS:
        raise DomError(f"{where(n)}: {o}: text-split {'|'.join(SPLITS)}")
    if "{{" in n.text or "datastream" in n.attrs or n.tag == "marquee":
        raise DomError(f"{where(n)}: {o}: text-split chỉ cho chữ tĩnh (chữ có {{{{ }}}}/datastream không tách được)")
    if n.kids or hasattr(n, "split_of"):
        raise DomError(f"{where(n)}: {o}: text-split trên phần tử đã có thẻ con hoặc trên một mảnh đã tách")
    if not n.attrs.get("id"):
        raise DomError(f"{where(n)}: {o}: text-split cần id (các mảnh có id '<id>.<i>')")
    pieces = split_pieces(n.text, mode)
    for i, (t, off) in enumerate(pieces):
        k = Node("span", {"id": f"{n.attrs['id']}.{i}"}, n.line, n.off)
        k.text, k.split_off, k.split_of = t, off, n
        k.up, k.idx, k.nsib, k.classes = n, i, len(pieces), set()
        n.kids.append(k)
    n.split = mode


def _stagger(c, base):
    """stagger-N on a container: the i-th placed child area (and its content, text-split pieces included) starts
    i*N ms later."""
    v = _get(c, "stagger")
    step = 0
    if v:
        step = ms_of(v, c, c.props["stagger"][1], "stagger")
    i = 0
    for k in c.kids:
        if k.tag != "area":
            k.stagger_off = base
            for p in k.kids:  # text-split pieces: their content's offset, then their own delay (--i) on top
                p.stagger_off = base
            continue
        off = base + i * step
        i += "rect" not in k.attrs
        k.stagger_off = off
        _stagger(k, off)


def _apply_all(n, Node, framework):
    if not hasattr(n, "props"):
        return  # a tag outside the subset: prepare.py refuses it with its line
    n.framework = framework
    _apply(n, Node)
    for k in list(n.kids) + getattr(n, "deffs", []):
        _apply_all(k, Node, framework)


def _get(n, k, d=None):
    return n.props[k][0] if k in n.props else d


def _apply(n, Node):
    """Computed props -> the attributes and inline style prepare.py reads."""
    P, st = n.props, []
    o = lambda k: P[k][1] if k in P else "style"  # noqa: E731
    if "visibility" in P:
        if P["visibility"][0] == "hidden":
            n.attrs["hidden"] = ""
        elif P["visibility"][0] == "visible":
            n.attrs.pop("hidden", None)
        else:
            raise DomError(f"{where(n)}: {o('visibility')}: visibility hidden|visible")
    if "z-index" in P:
        n.attrs["z"] = str(num_px(P["z-index"][0], n, o("z-index"), "z-index"))
    if n.tag in ("area", "template"):
        n.pad = tuple(num_px(_get(n, k, "0"), n, o(k), k) for k in
                      ("padding-top", "padding-right", "padding-bottom", "padding-left"))
        if n.tag == "area" and ("border-width" in P or "border-style" in P):
            bw = num_px(_get(n, "border-width", "1"), n, o("border-width"), "border-width")
            b = Node("border", {"id": n.attrs.get("id", "") + ".border", "type": _get(n, "border-style", "solid"),
                                "width": str(bw), "color": _get(n, "border-color", "#ffffff"),
                                "speed": _get(n, "border-speed", "8")}, n.line, n.off)
            b.props, b.kids = {}, []
            first = next((i for i, k in enumerate(n.kids) if k.tag == "border"), len(n.kids))
            n.kids.insert(first, b)
        elif "border-color" in P or "border-speed" in P:
            raise DomError(f"{where(n)}: {o('border-color')}: màu/tốc độ viền cần border hoặc border-N")
    fx = [o(k) for k in ("enter", "exit") if n.tag == "area" and k in n.own and P[k][0] != "none"]
    fx += [a for a, ks in getattr(n, "fx_alias", []) if any(subst(n.env[k], n.env, n, a) != "none" for k in ks
                                                            if k in n.env)]  # in:X through a package (in-X)
    if fx and not any(k.tag in TEXT_TAGS[:-1] + ("img", "video") for k in _walk(n)):  # in/out play on content only
        raise DomError(f"{where(n)}: {fx[0]}: in:/out: chạy trên nội dung (p, img, video) trong area; area này không "
                       "có nội dung nên hiệu ứng sẽ mất. Đặt lên nội dung, hoặc dùng animate-* cho area")
    for k in ("background", "opacity", "color", "text-align", "font-family", "font-size", "vertical-align",
              "white-space", "text-overflow", "mask"):
        if k in P and (n.tag not in OWN or k in OWN.get(n.tag, ())):
            if n.tag == "marquee" and (k in ("vertical-align", "white-space", "text-overflow", "font-size") or
                                       k == "font-family" and P[k][0] in ("auto", "5x7")):
                continue  # a marquee is one 5x7 line moved by the read position
            st.append(f"{k}:{P[k][0]}")
    anim = _anim(n)
    if anim:
        st.append(f"animation:{anim}")
    if n.tag in TEXT_TAGS or n.tag in ("img", "video"):
        _effects(n)
    if st or "style" in n.attrs:
        n.attrs["style"] = "; ".join(st)
    if not n.attrs.get("style"):
        n.attrs.pop("style", None)


def _anim(n):
    P = n.props
    name = _get(n, "animation-name")
    if "animation" in P and name is None:
        return P["animation"][0]
    if name is None or name == "none":
        return None
    dur = _get(n, "animation-duration") or (_get(n, "duration") if "duration" in n.own else None) or \
        ANIM_DEFAULT.get(name, "1000ms")  # an inherited dur-* times enter/exit, not the element's own loop
    ease = _get(n, "animation-timing-function", "ease-in-out")
    reps = _get(n, "animation-iteration-count", "infinite")
    delay = _ms_total(n)
    return f"{name} {dur} {ease} {reps}" + (f" {delay}ms" if delay else "")


def _ms_total(n):
    off = getattr(n, "stagger_off", 0)
    v = _get(n, "delay")
    if v:
        return ms_of(v, n, n.props["delay"][1], "delay") + off
    v = n.attrs.get("delay")
    if v is None:
        return off
    try:
        return ms_of(v, n, "delay", "delay") + off
    except DomError:
        if off:
            raise
        return 0  # a hand-written delay= that is not N[ms|s]: prepare.py reads (or refuses) it as written


def _effects(n):
    """enter/exit/speed/... -> in/out/speed/delay/dur/stay/keep attributes; marquee -> n.marquee."""
    P = n.props
    is_marq = n.tag == "marquee"
    for k, a in (("enter", "in"), ("exit", "out")):
        if k in P and P[k][0] != "none" and not is_marq and n.tag not in ("canvas",):
            n.attrs[a] = P[k][0]
    has_fx = "in" in n.attrs or "out" in n.attrs
    if "duration" in P and not _get(n, "animation-name") and has_fx:
        msv = ms_of(P["duration"][0], n, P["duration"][1], "dur")
        if msv not in SPEED_MS:
            raise DomError(f"{where(n)}: {P['duration'][1]}: dur {msv} ms không phải độ dài vào/ra của runtime "
                           f"(3000/speed: {', '.join(str(x) for x in sorted(SPEED_MS))})")
        n.attrs["speed"] = str(SPEED_MS[msv])
    elif "speed" in P:
        n.attrs["speed"] = P["speed"][0]
    if not is_marq:
        d = _ms_total(n)
        if d and (has_fx or "delay" in n.attrs):
            n.attrs["delay"] = f"{d}ms"
        for k, a in (("cycle", "dur"), ("stay", "stay")):
            if k in P:
                n.attrs[a] = P[k][0]
        if "keep" in P:
            n.attrs["keep"] = ""
    mq = _get(n, "marquee")
    if mq not in (None, "none"):
        if mq not in ("left", "right", "up", "down"):
            raise DomError(f"{where(n)}: {P['marquee'][1]}: marquee left|right|up|down")
        n.marquee = (mq, num_px(_get(n, "marquee-gap", "0"), n, "marquee-gap", "marquee-gap"))


# ------------------------------------------------------------------ layout

def _layout(c, box, ctx):
    """Places the areas inside container c (template or area) whose box is `box` (absolute). Sets each area's
    rect (relative to c's box) unless it was written by hand."""
    x0, y0, w0, h0 = box
    pt, pr, pb, pl = getattr(c, "pad", (0, 0, 0, 0))
    cx, cy, cw, ch = x0 + pl, y0 + pt, w0 - pl - pr, h0 - pt - pb
    kids = [k for k in c.kids if k.tag == "area"]
    mode = _get(c, "layout", "stack")
    if mode not in ("row", "col", "stack"):
        raise DomError(f"{where(c)}: layout row|col|stack")
    gap = num_px(_get(c, "gap", "0"), c, "gap", "gap")
    jc, ai = _get(c, "justify-content", "start"), _get(c, "align-items", "stretch")
    flow = [k for k in kids if "rect" not in k.attrs]
    for k in kids:
        if "rect" in k.attrs and any(p in k.props for p in ("width", "height", "top", "left", "right", "bottom",
                                                           "flex-grow")):
            raise DomError(f"{where(k)}: rect và kích thước/vị trí của CSS (w-, h-, top-…) cùng lúc")
    if mode == "stack":
        for k in flow:
            x, w = _axis(k, "left", "right", "width", cw, jc)
            y, h = _axis(k, "top", "bottom", "height", ch, ai)
            _set(k, cx + x, cy + y, w, h, box)
    else:
        row = mode == "row"
        main, cross = (cw, ch) if row else (ch, cw)
        for k in flow:
            for p in ("top", "left", "right", "bottom"):
                if p in k.props:
                    raise DomError(f"{where(k)}: {k.props[p][1]}: {p} chỉ dùng trong stack (row/col xếp tự động)")
        sizes, flex = [], []
        for k in flow:
            v = _get(k, "width" if row else "height")
            if v is not None and _get(k, "flex-grow") is None:
                sizes.append(length(v, main, k, "size", "width" if row else "height"))
            else:
                sizes.append(None)
                flex.append(k)
        rem = main - sum(s for s in sizes if s is not None) - gap * max(len(flow) - 1, 0)
        if rem < 0:
            ctx.warn.append((c.attrs.get("id", c.tag), f"các con tràn {-rem} px theo chiều {'ngang' if row else 'dọc'}"))
        share = max(rem, 0)
        for i, (k, s) in enumerate(zip(flow, sizes)):
            if s is None:
                j = flex.index(k)
                sizes[i] = share // len(flex) + (1 if j < share % len(flex) else 0)
        used = sum(sizes) + gap * max(len(flow) - 1, 0)
        free = max(main - used, 0) if not flex else 0
        pos = {"start": 0, "center": free // 2, "end": free}.get(jc, 0)
        g = gap + (free // (len(flow) - 1) if jc == "between" and len(flow) > 1 else 0)
        for k, s in zip(flow, sizes):
            cs = _get(k, "height" if row else "width")
            csz = length(cs, cross, k, "size", "height" if row else "width") if cs is not None else cross
            off = {"center": (cross - csz) // 2, "end": cross - csz}.get(ai, 0)
            if row:
                _set(k, cx + pos, cy + off, s, csz, box)
            else:
                _set(k, cx + off, cy + pos, csz, s, box)
            pos += s + g
    for k in kids:
        if "rect" in k.attrs:  # written by hand, relative to the parent's box; 'mod' units: prepare.area() only
            r = k.attrs["rect"].split(",")
            if len(r) == 4 and all(re.fullmatch(r"\s*-?[0-9]{1,6}(px)?\s*", v) for v in r):
                x, y, w, h = (int(v.strip().removesuffix("px")) for v in r)
                k.abs = (box[0] + x, box[1] + y, w, h)
            elif any(a.tag == "area" and "rect" not in a.attrs for a in k.kids):
                raise DomError(f"{where(k)}: rect có đơn vị mod không chứa area tự dàn được (viết rect bằng px)")
            else:
                continue
        _layout(k, k.abs, ctx)


def _axis(k, a, b, size, total, align):
    """stack: position and size on one axis from left/right/width (or top/bottom/height)."""
    va, vb, vs = _get(k, a), _get(k, b), _get(k, size)
    pa = length(va, total, k, "pos", a) if va is not None else None
    pb = length(vb, total, k, "pos", b) if vb is not None else None
    s = length(vs, total, k, "size", size) if vs is not None else None
    if s is None:
        s = total - (pa or 0) - (pb or 0)
    if pa is None and pb is not None:
        pa = total - pb - s
    if pa is None:
        pa = {"center": (total - s) // 2, "end": total - s}.get(align, 0)
    return pa, s


def _set(k, x, y, w, h, parent_box):
    k.abs = (x, y, w, h)
    k.attrs["rect"] = f"{x - parent_box[0]},{y - parent_box[1]},{w},{h}"
