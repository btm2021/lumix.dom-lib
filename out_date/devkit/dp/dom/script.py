#!/usr/bin/env python3
"""script.py: <script> blocks and bindings of a .dom -> the two .pdom sections "script trees" and "event bindings".

Format and language: docs/07_script_va_su_kien.md. Standard library only.

    python3 script.py in.dom out.lsb          # test bundle: section S + section E + stand-in element list
    python3 script.py in.dom --reverse        # compile, then print the trees back as source text
    python3 script.py in.dom --dump           # node table (index kind n kid aux val line)

The board never parses source: this tool resolves every name to a slot, checks types, arity, constant indices,
helpers, recursion, nesting depth and locals, and writes fixed-size records that keep the statement/expression
tree (no bytecode). Line numbers are .dom lines; errors name the element id.

Integration with the .pdom container (dom/prepare.py): VERSION, encode(text, elements=None) -> bytes and
decode(bytes) -> text; the bytes are the body of the SCRIPT section (id 3) after its owner_uid. Lower level:
compile_scene(elements, scripts, bindings) -> (section_S, section_E, scene).
The stand-in element list (kind 1 rect, 2 text, 5 group, 8 canvas) only exists so the C tests can build a scene.
"""
import json
import os
from fractions import Fraction
import re
import struct
import sys
import importlib.util


def _vendored(name, modname):  # htmlparser.py next to this file (CPython 3.12.11 html.parser), also under python3 -I
    if modname not in sys.modules:
        spec = importlib.util.spec_from_file_location(modname, os.path.join(os.path.dirname(os.path.abspath(__file__)), name))
        sys.dont_write_bytecode, sys.modules[modname] = True, importlib.util.module_from_spec(spec)
        spec.loader.exec_module(sys.modules[modname])
    return sys.modules[modname]


HTMLParser = _vendored("htmlparser.py", "lmx_htmlparser").HTMLParser

# ---------------------------------------------------------------------------------------------------- constants
S_MAJOR, S_MINOR, E_MAJOR, E_MINOR = 2, 0, 2, 0  # 2: element uids u32 = FNV-1a 32 of the .dom id (.pdom 2.0)
# Minor 1 (DOM Script 2): written in both S and E headers only when a scene uses something a minor-0 loader does not
# know (new node kinds, helpers >= 26, int() casts, natives, declared param/data, EV_DECL); else the bytes are the
# minor-0 bytes. E header of minor 1: 28 bytes (+ n_decl u16, decl record size u16, reserved u32), the decl
# records after the names blob. A minor-0 runtime refuses a minor-1 file at load (unknown node/event kind, or E
# length); rt_script.c minor 1 reads both.
MINOR_V1 = 1
VERSION = S_MAJOR << 8 | S_MINOR                 # `ver` of the .pdom SCRIPT section (id 3): stays 0x0200
S_HDR, SCR_HDR, NODE, FREC, AREC, VREC = 8, 72, 12, 12, 8, 8
E_HDR, FLD, EVT, BND = 20, 8, 16, 16
E_HDR1, DREC = 28, 24
D_PARAM, D_RANGE, D_STR = 1, 2, 16  # decl record flags (bits 2..3: lock role 0 none, 1 owner, 2 manager, 3 staff)
T_CODE = {"int": 1, "fix": 2, "bool": 3, "color": 4, "time": 5, "str": 6, "enum": 8}  # .pdom 3 PARAMS type codes
K_TEXT, K_GROUP, K_CANVAS = 2, 5, 8  # element kinds (.pdom: 2 text, 5 group, 8 canvas; elements[id]["kind"])
K_PROGRAM = 6  # a <program> (dom/prepare.py): not an element a script reads, so a program called "scene" does not hide scene.w
# A group (K_GROUP: an <area>/div with no background, rt_group) draws nothing; rt.h: hide and fade propagate to its
# children, positions do not. A script may write only these properties of a group:
GROUP_PROPS = ("alpha", "visible")
MAX_CALLS = 31           # nested calls of user functions the card follows (dp_vm.c dpvm_check: CK_DEPTH 32, d + 1 < 32);
#                          counted before the backend inlines (inlining only lowers it). The card has no other nesting
#                          bound: if / helpers / expressions are flat VM code (rt2's RTS_MAX_DEPTH 32 is gone)
MAX_NEST = 100           # source nesting the compiler reads (brackets, blocks, prefix operators, AST height): far
#                          below Python's recursion limit (an error, not RecursionError)
MAX_DIGITS = 4300        # digits of one decimal literal (Python's int() limit; script.ts refuses the same)
MAX_ARGS, MAX_LOCALS, MAX_CAT, MAX_STR = 8, 255, 16, 96
DEFAULT_BUDGET, FIELD_CAP, MAX_AFTER = 3000, 32, 8  # budget: steps per frame, ~1 ms on the chip (docs/07)
MAX_BUDGET = 50000       # per script (RTS_BUDGET_MAX): ~17 ms on the chip; the board refuses more
FIX_ONE = 1 << 16

# node kinds: statements 1..31, int expressions 32..47, string expressions 48..55, refs 56..
(N_BLOCK, N_EXPR, N_SETL, N_SETG, N_SETA, N_SETP, N_SETT, N_SETS, N_IF, N_WHILE, N_DO, N_FOR, N_SWITCH, N_CASE,
 N_BREAK, N_CONTINUE, N_RETURN, N_NOP, N_AFTER, N_ESETP, N_ESETT) = range(1, 22)
N_SETSR = 22  # minor 1: aux op (0 =, 1 +=), val local slot holding a string reference; kid string
N_CONST, N_LOCAL, N_GLOBAL, N_AGET, N_PROP, N_BIN, N_UN, N_COND, N_CALL, N_HELPER, N_STREQ, N_NATIVE, N_EPROP = \
    range(32, 45)
N_SREF, N_AGETR = 45, 46  # minor 1: string reference value (aux 0 literal, 1 string variable); array param [i]
N_STR, N_SVAR, N_SDATA, N_CAT, N_HELPERT, N_SCOND = range(48, 54)
N_SLOC = 54  # minor 1: the string a str parameter (local slot val) refers to
N_AREF, N_PREF, N_EPREF = 56, 57, 58
N_AREFL = 59  # minor 1: the array an array parameter (local slot val) refers to, as a helper argument
# String reference (a str parameter's int32 slot value, built by N_SREF): REF_LIT | len << 16 | offset in the string
# table, or REF_SV | string variable index. Array reference (an array parameter's slot): the array index (C_ARR).
REF_LIT, REF_SV = 0x40000000, 0x20000000
# minor 1: N_ESETP (aux op, val prop; kids el, value), N_ESETT (kids el, string), N_NATIVE (val native number, kids
# by its signature), N_EPROP (aux prop; kid el), N_EPREF (aux prop; kid el: an el handle's property as a helper
# argument, tween(e.x, ...))
V1_KINDS = {N_ESETP, N_ESETT, N_NATIVE, N_EPROP, N_EPREF, N_SETSR, N_SREF, N_AGETR, N_SLOC, N_AREFL}
KIND_NAME = {v: k[2:].lower() for k, v in globals().items() if k.startswith("N_")}

# binary operators (aux of N_BIN, and op of compound assignment)
OPS = ["", "+", "-", "*", "/", "%", "&", "|", "^", "<<", ">>", "==", "!=", "<", "<=", ">", ">=", "&&", "||",
       "*.", "/."]  # 19 MULQ, 20 DIVQ: fixed-point * and / (printed as * and /)
OP = {o: i for i, o in enumerate(OPS) if o}
OP_MULQ, OP_DIVQ = 19, 20
PREC = {"||": 2, "&&": 3, "|": 4, "^": 5, "&": 6, "==": 7, "!=": 7, "<": 8, "<=": 8, ">": 8, ">=": 8, "<<": 9,
        ">>": 9, "+": 10, "-": 10, "*": 11, "/": 11, "%": 11, "*.": 11, "/.": 11}
U_NEG, U_NOT, U_BNOT, U_I2F, U_FIX, U_INT, U_CAST = 1, 2, 3, 4, 5, 6, 7  # U_I2F = implicit int->fix, U_FIX = fix(x)
# U_CAST: written int(x) of a bool/color/time/enum value; the identity at run time (the type is compile-time only)
SET_INC, SET_LET, SET_CONST = 0x40, 0x80, 0x100              # flags in aux of N_SET*
C_DEC, C_HEX, C_COLOR, C_BOOL, C_FIX, C_MS, C_SEC, C_OMIT, C_MIN, C_NAMED = 0, 1, 2, 3, 4, 5, 6, 7, 8, 16
C_EL, C_DECL, C_KEY, C_ARR = 9, 10, 11, 12  # el constant (element table index, -1 = none); declared data index;
# keyword index; array index (an array passed to an array parameter)

# Types (DOM Script 2, docs/10 §6.1). Every scalar is one int32 slot at run time; the type is a compile-time fact
# (the board never sees it). "int", "fix" (Q16.16), "bool" (0/1), "color" (0xRRGGBB), "time" (ms), "e:Name" (enum
# member index 0..n-1). The debug-name blob keeps the non-int types (":fix", ":bool", ":color", ":time", ":e.Name")
# so that decode() prints them back.
SCALARS = ("int", "fix", "bool", "color", "time", "el")
CONST_TY = {C_COLOR: "color", C_BOOL: "bool", C_FIX: "fix", C_MS: "time", C_SEC: "time", C_MIN: "time", C_EL: "el"}
ROLES = ("owner", "manager", "staff")

PROPS = ["x", "y", "w", "h", "z", "src_x", "src_y", "alpha", "color", "clip_x", "clip_y", "clip_w", "clip_h",
         "visible", "k0"]  # k0: clock offset (ms) of a <particles> element; e.restart() is e.k0 = now() (ADR-0157 section 2)
PROP_TY = {"color": "color", "visible": "bool"}  # every other property is int
B_TEXT, B_DRAW = 0x80, 0x81
KEYS = {"k1": 1, "k2": 2, "k3": 3, "k4": 4, "left": 5, "right": 6, "up": 7, "down": 8, "ok": 9, "back": 10}
EV_KEY, EV_TAP, EV_COMMAND, EV_EVERY, EV_AFTER, EV_CHANGE, EV_DECL = 1, 2, 3, 4, 5, 6, 7  # EV_DECL: minor 1
EV_ENTER, EV_LEAVE = 8, 9  # minor 1: program i (param 1..255, the runtime's 1-based number) entered / left
EV_PARAMS = {EV_KEY: (0, 1), EV_TAP: (0, 2), EV_COMMAND: (0, 1), EV_EVERY: (0,), EV_AFTER: (0,), EV_CHANGE: (0,),
             EV_DECL: (0,), EV_ENTER: (0,), EV_LEAVE: (0,)}
ACTIONS = ["", "next", "prev", "pause", "resume", "screen_off"]
DEP_FIELD, DEP_FRAME = 0x8000, 0xFFFF

# helpers: name -> (id, argument kinds, result, draws into the canvas, every-frame dependency)
# argument kinds: I int, N int, fix or time (all promoted to one type, result has it), F fix (int promoted),
# C color, D time or int (ms), V the type of the element property given before it, X the element type of the array
# given before it, T string, A array, P element.property. Result: V nothing, I int, N (as N), T string, B bool,
# C color, F fix. On the board every number kind is one int32 ("I" in rt_script.c HSIG).
HELPERS = {
    "clear": (0, "C", "V", 1, 0), "fill": (1, "IIIIC", "V", 1, 0), "pixel": (2, "IIC", "V", 1, 0),
    "sprite": (3, "III", "V", 1, 0), "tiles": (4, "AIIII", "V", 1, 0), "text": (5, "IITC", "V", 1, 0),
    "anim": (6, "PVVDI", "V", 0, 0), "stop": (7, "P", "V", 0, 0), "done": (8, "P", "B", 0, 1),
    "rand": (9, "I", "I", 0, 1), "abs": (10, "N", "N", 0, 0), "min": (11, "NN", "N", 0, 0),
    "max": (12, "NN", "N", 0, 0), "clamp": (13, "NNN", "N", 0, 0), "muldiv": (14, "III", "I", 0, 0),
    "now": (15, "", "I", 0, 1), "seed": (16, "I", "V", 0, 0), "num": (17, "T", "I", 0, 0),
    "len": (18, "A", "I", 0, 0), "emit": (19, "TI", "V", 0, 0), "hit": (20, "IIIIIIII", "B", 0, 0),
    "str": (21, "I", "T", 0, 0), "pad": (22, "II", "T", 0, 0), "fixed": (23, "FI", "T", 0, 0),
    "vnd": (24, "I", "T", 0, 0), "setall": (25, "AX", "V", 0, 0),
    # DOM Script 2 (docs/10 §6.7). tween is the new name of anim (same helper; anim stays accepted for now).
    "tween": (6, "PVVDI", "V", 0, 0), "lerp": (26, "NNF", "N", 0, 0), "mix": (27, "CCF", "C", 0, 0),
    "sin": (28, "F", "F", 0, 0), "cos": (29, "F", "F", 0, 0), "upper": (30, "T", "T", 0, 0),
    "lower": (31, "T", "T", 0, 0), "rgb": (32, "III", "C", 0, 0),
    "stale": (33, "Q", "B", 0, 1),  # Q: a declared `data` name (a constant decl index on the board)
    # programs and themes (docs/10 4, 6.4): go(id) and scene.theme = x are deferred to the start of the next frame;
    # the "@" helpers are what scene.program, scene.program_ms, scene.theme, `scene.theme = x` and theme.<token>
    # compile to (not callable by name). take(e.prop): the script takes the property from its CSS track.
    "go": (34, "I", "V", 0, 0), "@program": (35, "", "I", 0, 1), "@program_ms": (36, "", "I", 0, 1),
    "@theme": (37, "", "I", 0, 1), "@theme_set": (38, "I", "V", 0, 0), "@theme_color": (39, "I", "I", 0, 1),
    "take": (40, "P", "V", 0, 0),
    # batch drawing (one helper call for n points / boxes; cost 1 + pixels / 16 like fill) and strings. pixels has
    # two forms: pixels(xs, ys, n, colour) and pixels(xs, ys, cs, n) (one colour per point: "@pixels_c"); len(s) of
    # a string compiles to "@slen" (characters); text_width(s): pixels of s in the runtime's default 5x7 font.
    "pixels": (41, "AAIC", "V", 1, 0), "@pixels_c": (42, "AAAI", "V", 1, 0), "fills": (43, "AAIIIC", "V", 1, 0),
    "@slen": (44, "T", "I", 0, 0), "bytes": (45, "T", "I", 0, 0), "sub": (46, "TII", "T", 0, 0),
    "text_width": (47, "T", "I", 0, 0),
}
# theme tokens (lumix.css-framework docs/09_css_2.md 6.1), numbered 0..8 in that order; theme_color(token) of the
# host. bg_gen and fx are not colours: not readable from script.
THEME_TOKENS = ["bg", "bg_alt", "ink", "ink_soft", "accent", "offer", "line", "bg_gen", "fx"]
COLOR_TOKENS = 7
# K1..K7 frames of a panel: the same rule as css.py frame_of (docs/09 8)
FRAMES = (Fraction(6), Fraction(4), Fraction(3), Fraction(2), Fraction(1), Fraction(1, 2), Fraction(1, 3))


def frame_of(W, H):
    """K number (1..7) of a W x H panel (as lumix.css-framework css.py frame_of)."""
    r2 = Fraction(W, H) ** 2
    for i in range(len(FRAMES) - 1):
        if r2 >= FRAMES[i] * FRAMES[i + 1]:
            return i + 1
    return len(FRAMES)


KINDS = ("sign", "interactive", "game")  # <description> kind; sys/input only for interactive and game
V1_HELPER = 26  # helpers from this id need minor 1

# sys/ natives (docs/11 section 2): module -> name -> (number, argument kinds, result). Kinds: I int, T string,
# Q a declared data name, K a keyword of NATIVE_KEYS. Result: I int, M time. Callable only after
# `import { name } from "sys/<module>"`. Costs and the host dispatch are in rt_script.c (NAT[]).
# Result X: an int with an effect (error code or 0 = queued; not in a binding): every native returns an int32 on the
# card (ADR-0156 section 2: E_NA, E_RATE, ...), so none is void. The table is ADR-0156 section 3 (flux
# 1.7.4); a number is never reused and its signature never changes. "util" is the old module, kept as an alias of the
# same numbers (decode prints the first module that has a number, so util first keeps old text byte for byte).
NATIVES = {
    "util": {"clock": (64, "", "I"), "date": (65, "", "I"), "weekday": (66, "", "I"), "emit": (67, "TI", "X"),
             "log": (68, "I", "X"), "board": (69, "K", "I"), "lunar": (70, "", "I")},
    "clock": {"clock": (64, "", "I"), "date": (65, "", "I"), "weekday": (66, "", "I"), "lunar": (70, "", "I"),
              "synced": (71, "", "I"), "epoch": (72, "", "I"), "tz": (73, "", "I")},
    "board": {"get": (69, "K", "I"), "text": (74, "QK", "X")},
    "data": {"subscribe": (80, "QT", "X"), "age": (81, "Q", "M"), "request": (82, "T", "X")},
    # sys/control (docs/11 2.3): plain host natives; the card's policy may refuse
    "control": {"emit": (67, "TI", "X"), "log": (68, "I", "X"), "brightness": (96, "I", "X"), "screen": (97, "B", "X"),
                "next": (98, "", "X"), "prev": (99, "", "X"), "hold": (101, "B", "X"), "relay": (100, "IB", "X")},
    # sys/net (ADR-0156 section 5): one request at a time on the card; the body comes back through data fields
    "net": {"get": (168, "QT", "X"), "post": (169, "QT", "X"), "add": (170, "KT", "X"), "status": (171, "", "I"),
            "size": (172, "", "I"), "pick": (173, "QT", "X"), "cancel": (174, "", "X")},
    "module": {"has": (184, "K", "I"), "relay": (100, "IB", "X"), "relay_get": (185, "I", "I"),
               "button": (186, "I", "I")},
}
# sys/input (docs/11 2.6): key(code, f), tap(e, f) at the top level of the <script>; they are events (EV_KEY /
# EV_TAP), the numbers go only to REQ. Only with kind interactive | game.
INPUT = {"key": 136, "tap": 137}
NATIVE_BY_NUM = {}
for _m, _d in NATIVES.items():
    for _k, _v in _d.items():
        NATIVE_BY_NUM.setdefault(_v[0], (_m, _k, _v))
# K arguments: keyword -> its index (fixed forever; 69 keeps the order of the first six)
NATIVE_KEYS = {
    69: ["brightness", "temp_c", "uptime_s", "rssi", "fps", "free_ram", "free_psram", "fw", "panel_w", "panel_h",
         "color_bits", "refresh_hz", "slot", "net", "vin_mv", "scene_ms"],
    74: ["name", "fw", "ip", "mac4", "ssid"],
    170: ["url", "header", "body"],
    184: ["relay", "button", "temp", "rtc", "sd", "usb", "speaker"],
}
# decode prints a native under its own name; one that is also a built-in helper (board text() vs canvas text()) gets
# the module-prefixed name, except emit (util's emit shadowed the helper since sys/ 1: kept)
NATIVE_LOCAL = {n: (k if k not in HELPERS or n == 67 else f"{m}_{k}") for n, (m, k, _) in NATIVE_BY_NUM.items()}
HELPER_BY_ID = {v[0]: k for k, v in HELPERS.items()}  # 6 -> "tween": decode prints the new name
SHOWN_AS = {"@slen": "len", "@pixels_c": "pixels"}  # hidden helpers written as a public name
RESERVED = {"let", "const", "function", "if", "else", "while", "do", "for", "switch", "case", "default", "break",
            "continue", "return", "true", "false", "data", "int", "fix", "import", "var", "enum", "param", "export",
            "none"}  # on / every / after: keywords only where an event or after(...) can stand (followed by "(")


def tyname(ty):
    if ty.startswith("a:"):  # array parameter (read-only reference)
        return tyname(ty[2:]) + "[]"
    return ty[2:] if ty.startswith("e:") else ty


def tytag(ty):
    """Debug-blob tag of a type ("" for int)."""
    if ty.startswith("a:"):
        return ":a." + (tytag(ty[2:])[1:] or "int")
    if ty == "data":  # a data parameter: not ":data", which marks a declared data global
        return ":decl"
    return "" if ty in ("int", "void") else ":e." + ty[2:] if ty.startswith("e:") else ":" + ty


def tag_ty(tags):
    """Type from the debug-blob tags of a name (inverse of tytag)."""
    for t in tags:
        if t in ("fix", "bool", "color", "time", "el", "str"):
            return t
        if t == "decl":
            return "data"
        if t.startswith("e."):
            return "e:" + t[2:]
        if t.startswith("a."):
            return "a:" + tag_ty([t[2:]])
    return "int"


class ScriptError(Exception):
    pass


def fnv(b):
    h = 2166136261
    for c in b:
        h = ((h ^ c) * 16777619) & 0xFFFFFFFF
    return h or 1


def s32(v):
    v &= 0xFFFFFFFF
    return v - (1 << 32) if v & 0x80000000 else v


# ---------------------------------------------------------------------------------------------------- lexer
PUNCT = ["===", "!==", ">>=", "<<=", "=>", "..", "==", "!=", "<=", ">=", "&&", "||", "<<", ">>", "+=", "-=", "*=", "/=",
         "%=", "&=", "|=", "^=", "++", "--"] + list("+-*/%&|^!~<>=?:;,.()[]{}")


class Tok:
    __slots__ = ("k", "v", "line", "fmt", "txt")

    def __init__(self, k, v, line, fmt=0, txt=None):
        self.k, self.v, self.line, self.fmt, self.txt = k, v, line, fmt, txt

    def __repr__(self):
        return f"{self.k}:{self.v!r}@{self.line}"


def lex(src, line, where):
    out, i, n = [], 0, len(src)

    def err(msg):
        raise ScriptError(f"dòng {line} ({where}): {msg}")
    while i < n:
        c = src[i]
        if c == "\n":
            line += 1
            i += 1
        elif c in " \t\r":
            i += 1
        elif src.startswith("//", i):
            while i < n and src[i] != "\n":
                i += 1
        elif src.startswith("/*", i):
            j = src.find("*/", i + 2)
            if j < 0:
                err("chú thích /* chưa đóng")
            line += src.count("\n", i, j)
            i = j + 2
        elif c.isdecimal():  # Nd only, what int() / float() read (isdigit() also takes '²')
            j = i
            if src.startswith(("0x", "0X"), i):
                j = i + 2
                while j < n and src[j] in "0123456789abcdefABCDEF_":
                    j += 1
                if not src[i + 2:j].replace("_", ""):
                    err(f"số '{src[i:j]}' sai")
                out.append(Tok("num", int(src[i + 2:j].replace("_", ""), 16), line, C_HEX))
            else:
                while j < n and (src[j].isdecimal() or src[j] in "._") and not src.startswith("..", j):
                    j += 1
                t = src[i:j].replace("_", "")
                if len(t) > MAX_DIGITS:
                    err(f"số dài quá {MAX_DIGITS} chữ số")

                def rnd(x):  # 1e400 * 60000 is inf: an error, not OverflowError
                    if abs(x) == float("inf"):
                        err(f"số '{t}' quá lớn")
                    return round(x)
                if src.startswith("ms", j) and not (j + 2 < n and (src[j + 2].isalnum() or src[j + 2] == "_")):
                    if "." in t:
                        err(f"'{t}ms': thời gian phải là số nguyên mili giây")
                    out.append(Tok("num", int(t), line, C_MS))
                    j += 2
                elif src.startswith("min", j) and not (j + 3 < n and (src[j + 3].isalnum() or src[j + 3] == "_")):
                    out.append(Tok("num", rnd(float(t) * 60000), line, C_MIN))
                    j += 3
                elif src.startswith("s", j) and not (j + 1 < n and (src[j + 1].isalnum() or src[j + 1] == "_")):
                    v = rnd(float(t) * 1000)
                    out.append(Tok("num", v, line, C_SEC))
                    j += 1
                elif "." in t:
                    if t.count(".") > 1:
                        err(f"số '{t}' sai")
                    out.append(Tok("fix", rnd(float(t) * FIX_ONE), line, C_FIX))
                else:
                    out.append(Tok("num", int(t), line, C_DEC))
            if j < n and (src[j].isalpha() or src[j] == "_"):
                err(f"số dính chữ: '{src[i:j + 1]}'")
            i = j
        elif c == "#":  # #rrggbb / #rgb colour, or #id element handle (an id that is also hex: by context)
            j = i + 1
            while j < n and (src[j].isalnum() or src[j] == "_"):
                j += 1
            h = src[i + 1:j]
            hexok = len(h) in (3, 6) and all(ch in "0123456789abcdefABCDEF" for ch in h)
            isid = bool(h) and h[0].isalpha() and h.islower() and all(ch.isalnum() or ch == "_" for ch in h)
            if hexok:
                hh = "".join(ch * 2 for ch in h) if len(h) == 3 else h
                out.append(Tok("num", int(hh, 16), line, C_COLOR, h if isid else None))
            elif isid:
                out.append(Tok("elid", h, line))
            else:
                err(f"'{src[i:j]}': màu phải là #rgb hoặc #rrggbb, phần tử là #id")
            i = j
        elif c.isalpha() or c == "_" or c == "$":
            j = i
            while j < n and (src[j].isalnum() or src[j] in "_$"):
                j += 1
            out.append(Tok("name", src[i:j], line))
            i = j
        elif c in "\"'`":
            j, buf = i + 1, []
            while j < n and src[j] != c:
                if src[j] == "\n":
                    err("chuỗi chưa đóng trên cùng dòng")
                if src[j] == "\\" and j + 1 < n:
                    buf.append({"n": "\n", "t": "\t", "\\": "\\", "'": "'", '"': '"', "`": "`"}.get(src[j + 1], src[j + 1]))
                    j += 2
                    continue
                buf.append(src[j])
                j += 1
            if j >= n:
                err("chuỗi chưa đóng")
            s = "".join(buf)
            if c == "`" and "${" in s:
                err("chuỗi mẫu `${}` chưa hỗ trợ, dùng \"a\" + b")
            out.append(Tok("str", s, line))
            i = j + 1
        else:
            for p in PUNCT:
                if src.startswith(p, i):
                    out.append(Tok("op", {"===": "==", "!==": "!="}.get(p, p), line))
                    i += len(p)
                    break
            else:
                err(f"ký tự lạ '{c}'")
    out.append(Tok("eof", None, line))
    return out


# ---------------------------------------------------------------------------------------------------- parser -> AST
class A:
    """AST node: k = kind string, line, plus fields."""

    def __init__(self, k, line, **kw):
        self.k, self.line = k, line
        self.__dict__.update(kw)


class Parser:
    def __init__(self, toks, where):
        self.t, self.i, self.where = toks, 0, where
        self.nest = 0

    def enter(self):
        """One level deeper (expression, statement, prefix operator): past MAX_NEST an error with its line."""
        self.nest += 1
        if self.nest > MAX_NEST:
            self.err(f"lồng quá {MAX_NEST} mức")

    def err(self, msg, tok=None):
        tok = tok or self.t[self.i]
        raise ScriptError(f"dòng {tok.line} ({self.where}): {msg}")

    def peek(self, k=0):
        return self.t[self.i + k]

    def at(self, v, k=0):
        t = self.t[self.i + k]
        return t.k in ("op", "name") and t.v == v

    def take(self, v=None):
        t = self.t[self.i]
        if v is not None and not (t.k in ("op", "name") and t.v == v):
            self.err(f"cần '{v}', gặp '{t.v if t.v is not None else 'hết script'}'")
        self.i += 1
        return t

    def name(self):
        t = self.t[self.i]
        if t.k != "name":
            self.err(f"cần tên, gặp '{t.v}'")
        if t.v in RESERVED:
            self.err(f"'{t.v}' là từ khoá")
        self.i += 1
        return t

    # ---- top level
    def program(self):
        decls = []
        while self.peek().k != "eof":
            decls.append(check_nest(self.top(), self.where))
        return decls

    def type_ann(self, inline_enum=False):
        """': int' / ': fix' / ': bool' / ': color' / ': time' / ': Enum' / ': str(N)' / ': int[N]' / ': byte[]'
        (+ ': enum(a, b)' for a param). Returns (base, n, arr): n=None scalar; base "e:Name" for an enum type,
        "inline" (n = member tokens) for enum(...)."""
        if self.at("enum") and inline_enum:
            t = self.take()
            self.take("(")
            ms = []
            while not self.at(")"):
                ms.append(self.name())
                if not self.at(")"):
                    self.take(",")
            self.take(")")
            if not ms:
                self.err("enum(...) cần ít nhất một giá trị", t)
            return "inline", ms, False
        if self.at("scene") and self.at(".", 1) and self.peek(2).v in ("program", "theme", "frame"):
            self.take()
            self.take(".")
            return "e:scene." + self.take().v, None, False
        t = self.name() if self.peek().v not in ("int", "fix") else self.take()
        base = {"int": "int", "bool": "bool", "number": "fix", "fix": "fix", "byte": "byte", "str": "str",
                "string": "str", "color": "color", "time": "time", "el": "el"}.get(t.v)
        if base is None:
            if t.v in ("asset",):
                self.err(f"kiểu '{t.v}' chưa hỗ trợ trong bản này", t)
            base = "e:" + t.v  # an enum type: checked by the compiler
        n = None
        if base == "str":
            n = FIELD_CAP
            if self.at("("):
                self.take("(")
                n = self.expr()
                self.take(")")
            return base, n, False
        if self.at("["):
            self.take("[")
            n = self.expr() if not self.at("]") else -1
            self.take("]")
            return base, n, True
        if base == "byte":
            self.err("byte chỉ dùng cho mảng: byte[N]", t)
        return base, None, False

    def tail_opts(self, kind):
        """param/data options after the default: [in a..b] ["label"] [lock(role)] / [stale T]"""
        o = dict(range=None, label=None, role=None, stale=None)
        while not self.at(";"):
            t = self.peek()
            if t.k == "name" and t.v == "in" and kind == "param" and o["range"] is None:
                self.take()
                lo = self.expr()
                self.take("..")
                o["range"] = (lo, self.expr())
            elif t.k == "str" and kind == "param" and o["label"] is None:
                o["label"] = self.take().v
            elif t.k == "name" and t.v == "lock" and kind == "param" and o["role"] is None:
                self.take()
                self.take("(")
                r = self.take()
                if r.v not in ROLES:
                    self.err(f"lock({r.v}): vai không có (có: {', '.join(ROLES)})", r)
                o["role"] = r.v
                self.take(")")
            elif t.k == "name" and t.v == "stale" and kind == "data" and o["stale"] is None:
                self.take()
                o["stale"] = self.unary()
            else:
                self.err(f"{kind}: không hiểu '{t.v}' (có: " +
                         ("in a..b, \"nhãn\", lock(vai)" if kind == "param" else "stale T") + ")")
        return o

    def top(self):
        t = self.peek()
        if self.at("import"):
            self.take()
            self.take("{")
            names, locs = [], []  # exported name, local name (import { a as b })
            while not self.at("}"):
                names.append(self.name())
                if self.at("as"):
                    self.take()
                    locs.append(self.name())
                else:
                    locs.append(names[-1])
                if not self.at("}"):
                    self.take(",")
            self.take("}")
            fr = self.take()
            if fr.k != "name" or fr.v != "from":
                self.err("import { a, b } from \"gói\"", fr)
            sp = self.take()
            if sp.k != "str":
                self.err("import ... from cần một chuỗi: \"fx/rain\", \"./luat.djs\", \"sys/util\"", sp)
            self.take(";")
            if not names:
                self.err("import { } rỗng", t)
            return A("import", t.line, names=names, locs=locs, spec=sp.v)
        if self.at("export"):
            self.take()
            if not (self.at("function") or self.at("const") or self.at("enum")):
                self.err("export chỉ cho function, const, enum (biến mức module là riêng của module)")
            d = self.top()
            d.export = True
            return d
        if self.at("let") or self.at("const") or self.at("var"):
            if self.at("var"):
                self.err("dùng let/const, không dùng var")
            const = self.take().v == "const"
            nm = self.name()
            ann = self.type_ann() if self.at(":") and self.take(":") else None
            init = None
            if self.at("="):
                self.take("=")
                init = self.expr()
            self.take(";")
            return A("global", t.line, name=nm.v, ann=ann, init=init, const=const)
        if self.at("function"):
            return self.function()
        if self.at("enum"):
            self.take()
            nm = self.name()
            self.take("{")
            ms = []
            while not self.at("}"):
                ms.append(self.name())
                if not self.at("}"):
                    self.take(",")
            self.take("}")
            if self.at(";"):
                self.take()
            return A("enum", t.line, name=nm.v, members=ms)
        if self.at("param") or (self.at("data") and self.peek(1).k == "name"):
            kind = self.take().v
            nm = self.name()
            self.take(":")
            ann = self.type_ann(inline_enum=kind == "param")
            if ann[2]:
                self.err(f"{kind} không là mảng", nm)
            self.take("=")
            init = self.expr()
            opts = self.tail_opts(kind)
            self.take(";")
            return A("decl", t.line, kind=kind, name=nm.v, ann=ann, init=init, **opts)
        if (self.at("key") or self.at("tap")) and self.at("(", 1):  # sys/input (checked by the compiler)
            kind = self.take().v
            self.take("(")
            spec = self.expr()
            self.take(",")
            h = self.handler()
            self.take(")")
            self.take(";")
            return A("event", t.line, kind=kind, spec=spec, handler=h)
        if (self.at("on") or self.at("every") or self.at("after")) and self.at("(", 1):
            kind = self.take().v
            self.take("(")
            spec = self.expr()
            self.take(",")
            h = self.handler()
            self.take(")")
            self.take(";")
            return A("event", t.line, kind=kind, spec=spec, handler=h)
        self.err("ở mức ngoài cùng chỉ có let/const, param, data, enum, function, on(...), every(...), after(...)")

    def params(self):
        self.take("(")
        ps = []
        while not self.at(")"):
            p = self.name()
            ty = "int"
            if self.at(":") and self.at("data", 1):  # a declared data handed on by name (stale, sys/data)
                self.take(":")
                self.take()
                ty = "data"
            elif self.at(":"):
                self.take(":")
                b, n, arr = self.type_ann()
                if b == "byte" or (b == "str" and arr) or (arr and n != -1):
                    self.err("tham số chỉ nhận int, fix, bool, color, time, el, enum, str (chuỗi truyền theo tên) "
                             "hoặc mảng chỉ đọc T[] (int[], fix[], bool[], color[], el[], enum[]; không byte[])", p)
                ty = "a:" + b if arr else b
            ps.append((p.v, ty, p.line))
            if not self.at(")"):
                self.take(",")
        self.take(")")
        return ps

    def function(self):
        t = self.take("function")
        nm = self.name()
        ps = self.params()
        ret = "void"
        if self.at(":"):
            self.take(":")
            r = self.take()
            ret = {"void": "void", "int": "int", "bool": "bool", "fix": "fix", "number": "fix", "color": "color",
                   "time": "time", "el": "el"}.get(r.v)
            if ret is None:
                if r.k != "name" or r.v in RESERVED or r.v in ("str", "string", "byte"):
                    self.err(f"hàm chỉ trả về void, int, fix, bool, color, time hoặc enum (gặp '{r.v}')", r)
                ret = "e:" + r.v
        return A("function", t.line, name=nm.v, params=ps, ret=ret, body=self.block(), anon=False)

    def handler(self):
        """name | "action" | (params) => { ... } | () => expr"""
        t = self.peek()
        if t.k == "str":
            self.take()
            return A("action", t.line, name=t.v)
        if t.k == "name" and not self.at("(", 1):
            self.take()
            return A("ref", t.line, name=t.v)
        ps = self.params()
        self.take("=>")
        if self.at("{"):
            body = self.block()
        else:
            e = self.expr()
            body = A("block", e.line, stmts=[A("exprstmt", e.line, e=e)])
        return A("function", t.line, name=None, params=ps, ret="void", body=body, anon=True)

    # ---- statements
    def block(self):
        t = self.take("{")
        stmts = []
        while not self.at("}"):
            if self.peek().k == "eof":
                self.err("thiếu '}'", t)
            stmts.append(self.stmt())
        self.take("}")
        return A("block", t.line, stmts=stmts)

    def stmt(self):
        self.enter()
        s = self.stmt1()
        self.nest -= 1
        return s

    def stmt1(self):
        t = self.peek()
        if self.at("{"):
            return self.block()
        if self.at("let") or self.at("const"):
            s = self.local_decl()
            self.take(";")
            return s
        if self.at("if"):
            self.take()
            self.take("(")
            c = self.expr()
            self.take(")")
            a = self.stmt()
            b = None
            if self.at("else"):
                self.take()
                b = self.stmt()
            return A("if", t.line, c=c, a=a, b=b)
        if self.at("while"):
            self.take()
            self.take("(")
            c = self.expr()
            self.take(")")
            return A("while", t.line, c=c, body=self.stmt())
        if self.at("do"):
            self.take()
            body = self.stmt()
            self.take("while")
            self.take("(")
            c = self.expr()
            self.take(")")
            self.take(";")
            return A("do", t.line, c=c, body=body)
        if self.at("for"):
            self.take()
            self.take("(")
            if self.peek().k == "name" and self.peek(1).k == "name" and self.peek(1).v == "in":
                nm = self.name()
                self.take()
                lo = self.expr()
                if not self.at(".."):  # for (e in all(".x"))
                    self.take(")")
                    return A("each", t.line, name=nm.v, idx=None, src=lo, body=self.stmt())
                self.take("..")
                hi = self.expr()
                self.take(")")
                return A("range", t.line, name=nm.v, lo=lo, hi=hi, body=self.stmt())
            if self.peek().k == "name" and self.at(",", 1) and self.peek(2).k == "name" and self.peek(3).v == "in":
                nm = self.name()  # for (e, i in all(".x"))
                self.take(",")
                ix = self.name()
                self.take()
                src = self.expr()
                self.take(")")
                return A("each", t.line, name=nm.v, idx=ix.v, src=src, body=self.stmt())
            init = None if self.at(";") else (self.local_decl() if self.at("let") else self.simple())
            self.take(";")
            c = None if self.at(";") else self.expr()
            self.take(";")
            step = None if self.at(")") else self.simple()
            self.take(")")
            return A("for", t.line, init=init, c=c, step=step, body=self.stmt())
        if self.at("switch"):
            self.take()
            self.take("(")
            c = self.expr()
            self.take(")")
            self.take("{")
            cases = []
            while not self.at("}"):
                ct = self.peek()
                if self.at("case"):
                    self.take()
                    v = self.expr()
                else:
                    self.take("default")
                    v = None
                self.take(":")
                body = []
                while not (self.at("case") or self.at("default") or self.at("}")):
                    body.append(self.stmt())
                cases.append(A("case", ct.line, v=v, body=body))
            self.take("}")
            return A("switch", t.line, c=c, cases=cases)
        if self.at("break") or self.at("continue"):
            self.take()
            self.take(";")
            return A(t.v, t.line)
        if self.at("return"):
            self.take()
            e = None if self.at(";") else self.expr()
            self.take(";")
            return A("return", t.line, e=e)
        if self.at("after") and self.at("(", 1):
            self.take()
            self.take("(")
            d = self.expr()
            self.take(",")
            h = self.handler()
            self.take(")")
            self.take(";")
            return A("after", t.line, d=d, handler=h)
        if self.at("function"):
            self.err("hàm lồng trong hàm chưa hỗ trợ: khai báo ở mức ngoài cùng")
        s = self.simple()
        self.take(";")
        return s

    def local_decl(self):
        t = self.take()
        nm = self.name()
        ty = None
        if self.at(":"):
            self.take(":")
            b, n, arr = self.type_ann()
            if arr or b in ("str", "byte"):
                self.err("biến cục bộ chỉ là số (int, fix, bool, color, time, enum); mảng và chuỗi khai báo ở mức "
                         "ngoài cùng", nm)
            ty = b
        init = None
        if self.at("="):
            self.take()
            init = self.expr()
        elif t.v == "const":
            self.err("const cần giá trị", nm)
        return A("local", t.line, name=nm.v, ty=ty, init=init, const=t.v == "const")

    def simple(self):
        t = self.peek()
        e = self.postfix()
        if self.peek().k == "op" and self.peek().v in ("=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<=", ">>="):
            op = self.take().v
            return A("assign", t.line, target=e, op=op[:-1], e=self.expr(), inc=False)
        if self.at("++") or self.at("--"):
            op = self.take().v
            return A("assign", t.line, target=e, op=op[0], e=A("num", t.line, v=1, fmt=C_DEC), inc=True)
        if e.k == "restart":  # el.restart() = el.k0 = now(): a <particles> element starts its chùm again
            return A("assign", t.line, target=A("member", t.line, a=e.a, m="k0"), op="", inc=False,
                     e=A("call", t.line, name="now", args=[]))
        if e.k != "call":
            self.err("câu lệnh phải là gán, ++/-- hoặc lời gọi hàm", t)
        return A("exprstmt", t.line, e=e)

    # ---- expressions
    def expr(self):
        self.enter()
        c = self.binary(2)
        if self.at("?"):
            t = self.take()
            a = self.expr()
            self.take(":")
            b = self.expr()
            c = A("cond", t.line, c=c, a=a, b=b)
        self.nest -= 1
        return c

    def binary(self, prec):
        left = self.unary()
        while True:
            t = self.peek()
            p = PREC.get(t.v) if t.k == "op" else None
            if p is None or p < prec:
                return left
            self.take()
            right = self.binary(p + 1)
            left = A("bin", t.line, op=t.v, a=left, b=right)

    def unary(self):
        t = self.peek()
        if t.k == "op" and t.v in ("-", "!", "~", "+"):
            self.take()
            self.enter()
            e = self.unary()
            self.nest -= 1
            if t.v == "+":
                return e
            if t.v == "-" and e.k == "num" and e.fmt == C_COLOR:
                self.err("màu không có dấu âm (-#rgb): màu là #rgb hoặc #rrggbb", t)
            if t.v == "-" and e.k in ("num", "fixlit") and not getattr(e, "neg", False):
                e.v, e.neg = -e.v, True
                return e
            return A("un", t.line, op=t.v, e=e)
        return self.postfix()

    def postfix(self):
        e = self.primary()
        while True:
            t = self.peek()
            if self.at("("):
                if e.k == "member" and e.m == "restart":  # el.restart(): the one method (a statement, see simple())
                    self.take()
                    self.take(")")
                    e = A("restart", t.line, a=e.a)
                    continue
                if e.k != "name":
                    self.err("chỉ gọi được hàm theo tên (không gọi qua biến)")
                self.take()
                args = []
                while not self.at(")"):
                    args.append(self.expr())
                    if not self.at(")"):
                        self.take(",")
                self.take(")")
                e = A("call", t.line, name=e.name, args=args)
            elif self.at("["):
                self.take()
                ix = self.expr()
                self.take("]")
                e = A("index", t.line, a=e, i=ix)
            elif self.at("."):
                self.take()
                m = self.take()
                if m.k != "name":
                    self.err("cần tên thuộc tính sau '.'", m)
                if e.k == "num" and e.hid:  # #b10.x, #abc.x: a colour has no property, so the id is an element
                    e = A("elref", e.line, name=e.hid)
                e = A("member", t.line, a=e, m=m.v)
            else:
                return e

    def primary(self):
        t = self.take()
        if t.k == "num":
            return A("num", t.line, v=t.v, fmt=t.fmt, hid=t.txt)
        if t.k == "elid":
            return A("elref", t.line, name=t.v)
        if t.k == "fix":
            return A("fixlit", t.line, v=t.v)
        if t.k == "str":
            return A("str", t.line, v=t.v)
        if t.k == "name":
            if t.v in ("true", "false"):
                return A("num", t.line, v=int(t.v == "true"), fmt=C_BOOL)
            if t.v == "none":
                return A("none", t.line)
            if t.v in ("int", "fix") and self.at("("):
                return A("name", t.line, name=t.v)
            if t.v in RESERVED - {"data"}:
                self.err(f"'{t.v}' không dùng được trong biểu thức", t)
            return A("name", t.line, name=t.v)
        if t.k == "op" and t.v == "(":
            e = self.expr()
            self.take(")")
            return e
        if t.k == "op" and t.v == "[":
            items = []
            while not self.at("]"):
                items.append(self.expr())
                if not self.at("]"):
                    self.take(",")
            self.take("]")
            return A("list", t.line, items=items)
        self.err(f"không hiểu '{t.v}'", t)


def check_nest(root, where):
    """root (a parsed declaration or binding) at most MAX_NEST levels high, checked without recursion: an operator
    chain (a + b + ..., many {{ }} in one text) is built by a loop, but the later passes walk it recursively."""
    todo = [(root, 1)]
    while todo:
        a, d = todo.pop()
        if d > MAX_NEST:
            raise ScriptError(f"dòng {root.line} ({where}): lồng quá {MAX_NEST} mức")
        vals = list(a.__dict__.values())
        while vals:
            v = vals.pop()
            if isinstance(v, A):
                todo.append((v, d + 1))
            elif isinstance(v, (list, tuple)):
                vals.extend(v)
    return root


# ---------------------------------------------------------------------------------------------------- IR
class N:
    """Tree node as it goes into the section: kind, aux, val, kids. cls: S statement, I int/fix, T string, C case,
    A/P refs. ty: 'int' | 'fix' for I nodes."""
    __slots__ = ("kind", "line", "aux", "val", "kids", "cls", "ty")

    def __init__(self, kind, line, aux=0, val=0, kids=(), cls="S", ty="int"):
        self.kind, self.line, self.aux, self.val, self.kids, self.cls, self.ty = kind, line, aux, val, list(kids), cls, ty


def cls_of(kind):
    if kind == N_CASE:
        return "C"
    if kind < 32:
        return "S"
    if kind < 48:
        return "I"
    if kind < 56:
        return "T"
    return "R"


class Script:
    def __init__(self, idx, where, owner_uid, canvas):
        self.idx, self.where, self.owner_uid, self.canvas = idx, where, owner_uid, canvas
        self.globals, self.arrays, self.strvars = [], [], []  # (name, type, init/len...)
        self.consts = []                                       # (name, value, type[, inline enum])
        self.enums = {}                                        # enum type name -> dict(members, inline)
        self.decls = []                                        # param/data declarations (declarations())
        self.names = {}                                        # name -> ('g'|'a'|'s'|'c'|'f', index)
        self.funcs = []                                        # dicts
        self.elems = []                                        # uids referenced
        self.strings = bytearray()
        self.data = bytearray()
        self.budget, self.seed = DEFAULT_BUDGET, 1
        self.sheet = None                                      # (name, w, h, tw, th)
        self.n_after = 0
        self.natives = set()                                   # sys/ native numbers called
        self.owns, self.takes, self.elvals = [], set(), set()  # one-owner rule: script writes, take(), el values
        self.str_calls = []  # arguments of str parameters (check_str_writes)
        self.root, self.mods = None, []                        # Module of the <script>, imported modules

    def elem(self, uid):
        if uid not in self.elems:
            self.elems.append(uid)
        return self.elems.index(uid)

    def string(self, b):
        i = self.strings.find(b)
        if i < 0:
            i = len(self.strings)
            self.strings.extend(b)
        return i


class Scene:
    """What the container knows about the elements: by DOM id -> dict(uid, kind, cap, line)."""

    def __init__(self, elements):
        self.el = elements
        self.fields = []        # data field names
        self.scripts = []
        self.events = []        # dicts
        self.binds = []         # dicts
        self.decls = []         # declared param/data of every script, in order: the decl index (E decl records)
        self.inputs = set()     # sys/input numbers used (REQ only)
        self.info = {}          # what the caller knows of the scene (compile_scene `scene`)

    def field(self, name, line, where):
        if not name or not all(0x21 <= ord(c) <= 0x7E for c in name):
            raise ScriptError(f"dòng {line} ({where}): tên trường dữ liệu '{name}' sai")
        if name not in self.fields:
            self.fields.append(name)
        return self.fields.index(name)


# ---------------------------------------------------------------------------------------------------- checker + IR builder
class Compiler:
    def __init__(self, scene, scr):
        self.scene, self.s = scene, scr
        self.where = scr.where
        self.fn = None            # function being compiled (dict)
        self.scopes = []
        self.loops = 0
        self.switches = 0
        self.in_bind = False
        self.mod = None           # module being compiled (None: the <script> itself, no imports)

    def err(self, line, msg):
        raise ScriptError(f"dòng {line} ({self.where}): {msg}")

    # ---- names through the module being compiled (docs/10 6.3): the <script> sees its own names and what it
    # imports; a module (.djs) sees only its own declarations and its imports, under their internal names
    def rn(self, name):
        m = self.mod
        if m is None:
            return name
        if m.root:
            return m.map.get(name, name)
        return m.map.get(name, "\0" + name)

    def look(self, name):
        return self.s.names.get(self.rn(name))

    def enum_name(self, name):
        n = self.rn(name)
        return n if n in self.s.enums else None

    def in_module(self):
        return self.mod is not None and not self.mod.root

    # ---- scene: programs, themes, frame, size (docs/10 4, 6.4); what the caller gave in scene.info
    def builtin_enum(self, name, line=0):
        """scene.program / scene.theme / scene.frame: enums made from the caller's program ids, theme names, K1..K7,
        declared on first use (members "scene.program.<id>", written bare)."""
        if name in self.s.enums:
            return name
        info = self.scene.info
        members = {"scene.program": info.get("programs"), "scene.theme": info.get("themes"),
                   "scene.frame": [f"K{i}" for i in range(1, 8)]}.get(name)
        if not members:
            what = {"scene.program": "program (danh sách program của scene)", "scene.theme": "theme (@theme của CSS)"}
            self.err(line, f"{name}: scene không có {what.get(name, name)}")
        mod = self.mod
        self.mod = None
        self.declare_enum(name, [Tok("name", m, line) for m in members], line, builtin=True)
        self.mod = mod
        return name

    def scene_const(self, nm, v, line, ty="int"):
        r = self.s.names.get(nm)
        if r is None:
            self.s.names[nm] = r = ("c", len(self.s.consts))
            self.s.consts.append((nm, v, ty))
        return N(N_CONST, line, C_NAMED + r[1], v, cls="I", ty=ty)

    def scene_member(self, e, line):
        """scene.w / .h / .frame (constants), scene.program / .program_ms / .theme (host, each frame), theme.<token>."""
        if self.in_module():
            self.err(line, f"module không đọc {e.a.name}.{e.m} (nhận giá trị qua tham số)")
        if e.a.name == "theme":
            if e.m not in THEME_TOKENS[:COLOR_TOKENS]:
                self.err(line, f"theme.{e.m}: token màu không có (có: {', '.join(THEME_TOKENS[:COLOR_TOKENS])})")
            self.read(DEP_FRAME)
            k = N(N_CONST, line, C_KEY, THEME_TOKENS.index(e.m), cls="I")
            return N(N_HELPER, line, 0, HELPERS["@theme_color"][0], [k], cls="I", ty="color")
        W, H = self.scene.info["size"]
        if e.m in ("w", "h"):
            return self.scene_const(f"scene.{e.m}", W if e.m == "w" else H, line)
        if e.m == "frame":
            en = self.builtin_enum("scene.frame", line)
            return self.scene_const("scene.frame", frame_of(W, H) - 1, line, "e:" + en)
        hid, ty = {"program": ("@program", "e:" + "scene.program"), "program_ms": ("@program_ms", "time"),
                   "theme": ("@theme", "e:scene.theme")}.get(e.m, (None, None))
        if hid is None:
            self.err(line, f"scene.{e.m} không có (có: w, h, frame, program, program_ms, theme)")
        if ty.startswith("e:"):
            self.builtin_enum(ty[2:], line)
        self.read(DEP_FRAME)
        return N(N_HELPER, line, 0, HELPERS[hid][0], [], cls="I", ty=ty)

    def is_scene(self, a):
        return a.k == "name" and a.name in ("scene", "theme") and not self.lookup_local(a.name) and \
            self.look(a.name) is None and self.scene.el.get(a.name, {}).get("kind") in (None, K_PROGRAM)

    def own(self, el, prop, line):
        """One-owner rule: the script writes el.prop (el None: through an el value, any element it can hold)."""
        self.s.owns.append((el, prop, line, self.where))

    def native_names(self):
        """sys/ natives imported by the module being compiled: name -> (number, kinds, result)."""
        return self.mod.natives if self.mod is not None else {}

    # ---- element handles (docs/10 6.4)
    @staticmethod
    def is_all(e):
        return e.k == "call" and e.name == "all"

    def all_array(self, e):
        """all(".cls"): a read-only el[n] array of the elements with that class, in document order (one hidden array
        per class, named all(".cls") so that decode prints the call back)."""
        if self.in_module():
            self.err(e.line, "module không dùng all(...) (nhận mảng/phần tử el qua tham số)")
        if len(e.args) != 1 or e.args[0].k != "str" or not e.args[0].v.startswith(".") or len(e.args[0].v) < 2:
            self.err(e.line, 'all(".lớp"): một chuỗi hằng, bộ chọn lớp')
        cls = e.args[0].v[1:]
        nm = f'all(".{cls}")'
        r = self.s.names.get(nm)
        if r:
            return r[1]
        ids = [i for i, v in self.scene.el.items() if cls in (v.get("classes") or ())]
        if not ids:
            self.err(e.line, f'all(".{cls}"): không phần tử nào có lớp "{cls}"')
        vals = [self.s.elem(self.scene.el[i]["uid"]) for i in ids]
        self.s.elvals.update(ids)
        s = self.s
        init = len(s.data)
        s.data += struct.pack(f"<{len(vals)}i", *vals)
        s.names[nm] = ("a", len(s.arrays))
        s.arrays.append(dict(name=nm, ty="el", n=len(vals), init=init, line=e.line, ro="all"))
        return s.names[nm][1]

    def array_param(self, a):
        """(slot, type) of a name that is an array parameter (type "a:T"), else None."""
        loc = self.lookup_local(a.name) if a.k == "name" and self.fn is not None else None
        return (loc[0], loc[1]) if loc and loc[1].startswith("a:") else None

    def array_arg(self, a, what):
        """An array given to a helper ('A'): (ref node, element type, script array index or None)."""
        prm = self.array_param(a)
        if prm is not None:
            return N(N_AREFL, a.line, 0, prm[0], cls="R"), prm[1][2:], None
        if not self.is_all(a) and (a.k != "name" or (self.look(a.name) or ("",))[0] != "a"):
            self.err(a.line, f"{what}(): tham số phải là tên mảng")
        ai = self.array_of(a, a.line)
        return N(N_AREF, a.line, 0, ai, cls="R"), self.s.arrays[ai]["ty"], ai

    def is_array(self, a):
        """a names an array (script array, all(".x"), array parameter): len(a) is its length, not a string's."""
        if self.is_all(a) or self.array_param(a) is not None:
            return True
        return a.k == "name" and not self.lookup_local(a.name) and (self.look(a.name) or ("",))[0] == "a"

    def array_of(self, a, line):
        """Array index of `name` or all(".cls")."""
        if self.is_all(a):
            ai = self.all_array(a)
        else:
            r = self.look(a.name) if a.k == "name" and not self.lookup_local(a.name) else None
            if not r or r[0] != "a":
                self.err(line, "chỉ số [] chỉ dùng cho mảng khai báo ở mức ngoài cùng")
            ai = r[1]
        return ai

    def el_handle(self, e):
        """An expression whose value is an el (not an element id written bare, which stays a static property)."""
        if e.k in ("elref", "none"):
            return e.k == "none"
        if e.k == "name":
            loc = self.lookup_local(e.name)
            if loc:
                return loc[1] == "el"
            r = self.look(e.name)
            return bool(r and r[0] == "g" and self.s.globals[r[1]]["ty"] == "el")
        if e.k == "index":
            if self.is_all(e.a):
                return True
            prm = self.array_param(e.a)
            if prm is not None:
                return prm[1] == "a:el"
            r = self.look(e.a.name) if e.a.k == "name" else None
            return bool(r and r[0] == "a" and self.s.arrays[r[1]]["ty"] == "el")
        if e.k == "call":
            r = self.look(e.name)
            return bool(r and r[0] == "f" and self.s.funcs[r[1]]["ret"] == "el")
        return e.k == "cond"

    # ---- types
    @staticmethod
    def ast_lit(e):
        """A plain integer literal in the source (12, -3, 0xff): converts to bool (0/1), color or time."""
        return e is not None and e.k == "num" and e.fmt in (C_DEC, C_HEX)

    @staticmethod
    def is_lit(n):
        return n.kind == N_CONST and n.aux in (C_DEC, C_HEX) and n.ty == "int"

    def resolve_ty(self, ty, line):
        if ty.startswith("a:"):
            return "a:" + self.resolve_ty(ty[2:], line)
        if ty.startswith("e:scene."):
            return "e:" + self.builtin_enum(ty[2:], line)
        if ty.startswith("e:"):
            en = self.enum_name(ty[2:])
            if en is None:
                self.err(line, f"kiểu '{ty[2:]}' không có (int, fix, bool, color, time, el, str(N) hoặc enum đã khai báo)")
            return "e:" + en
        return ty

    def lit_ok(self, v, ty, line):
        if ty == "bool" and v not in (0, 1):
            self.err(line, f"bool chỉ nhận true/false (gặp {v})")
        if ty == "color" and not 0 <= v <= 0xFFFFFF:
            self.err(line, f"màu {v} ngoài 0..0xffffff")

    def conv_lit(self, n, ty, line):
        self.lit_ok(n.val, ty, line)
        return N(N_CONST, n.line, n.aux, n.val, cls="I", ty=ty)

    def coerce(self, n, ty, line):
        if n.cls != "I":
            self.err(line, "cần số, gặp chuỗi")
        if ty == "byte":
            if n.ty == "fix":
                self.err(line, "gán số fix vào mảng byte: dùng int(x)")
            if n.ty != "int":
                self.err(line, f"mảng byte nhận số nguyên, gặp {tyname(n.ty)}: dùng int(x)")
            return n
        if n.ty == ty:
            return n
        if ty == "fix" and n.ty == "int":
            return N(N_UN, line, U_I2F, kids=[n], cls="I", ty="fix")
        if ty in ("bool", "color", "time") and self.is_lit(n):
            return self.conv_lit(n, ty, line)
        if ty == "int" and n.ty == "fix":
            self.err(line, "gán số fix vào biến int: dùng int(x) (làm tròn xuống)")
        if ty == "int":
            self.err(line, f"cần int, gặp {tyname(n.ty)}: dùng int(x)")
        self.err(line, f"cần {tyname(ty)}, gặp {tyname(n.ty)}")

    def const_conv(self, v, vty, ty, e, line):
        """A constant (v, vty) as type ty (declarations): int->fix, integer literal->bool/color/time."""
        if vty == ty or (ty == "byte" and vty == "int"):
            return v
        if ty == "fix" and vty == "int":
            return v << 16
        if ty in ("bool", "color", "time") and vty == "int" and self.ast_lit(e):
            self.lit_ok(v, ty, line)
            return v
        if ty in ("int", "byte") and vty == "fix":
            self.err(line, "số lẻ cho biến int: khai báo ': fix'")
        self.err(line, f"giá trị kiểu {tyname(vty)} cho {tyname(ty)}")

    def common(self, a, b, line, what):
        """Bring two numbers to one type: int+fix -> fix, an integer literal -> the other side's bool/color/time."""
        if a.ty == b.ty:
            return a, b, a.ty
        if a.ty in ("int", "fix") and b.ty in ("int", "fix"):
            return self.coerce(a, "fix", line), self.coerce(b, "fix", line), "fix"
        if self.is_lit(a) and b.ty in ("bool", "color", "time"):
            return self.conv_lit(a, b.ty, line), b, b.ty
        if self.is_lit(b) and a.ty in ("bool", "color", "time"):
            return a, self.conv_lit(b, a.ty, line), a.ty
        self.err(line, f"{what}: không trộn được {tyname(a.ty)} và {tyname(b.ty)}")

    def enum_member(self, en, m):
        """(const index, value) of member m of enum en, or None."""
        r = self.s.names.get(f"{en}.{m}")
        return (r[1], self.s.consts[r[1]][1]) if r and r[0] == "c" else None

    def bare(self, e):
        """A name that is not declared (maybe an enum member resolved by the expected type)."""
        return e.k == "name" and not self.lookup_local(e.name) and self.look(e.name) is None

    # ---- constants
    @staticmethod
    def int_op(op, x, y):
        f = {"+": lambda: x + y, "-": lambda: x - y, "*": lambda: x * y,
             "/": lambda: abs(x) // abs(y) * (1 if (x < 0) == (y < 0) else -1),
             "%": lambda: abs(x) % abs(y) * (1 if x >= 0 else -1), "&": lambda: x & y, "|": lambda: x | y,
             "^": lambda: x ^ y, "<<": lambda: x << (y & 31), ">>": lambda: x >> (y & 31),
             "==": lambda: int(x == y), "!=": lambda: int(x != y), "<": lambda: int(x < y),
             "<=": lambda: int(x <= y), ">": lambda: int(x > y), ">=": lambda: int(x >= y),
             "&&": lambda: int(bool(x and y)), "||": lambda: int(bool(x or y))}[op]
        return s32(f())

    def const_eval(self, e, want=None):
        """Value of a constant expression (int or fix raw) and its type, or None. want: the expected type (an enum
        member may then be written bare)."""
        if e.k == "num" and want == "el" and getattr(e, "hid", None) in self.scene.el:
            e = A("elref", e.line, name=e.hid)
        if e.k == "num":
            return e.v, CONST_TY.get(e.fmt, "int")
        if e.k == "fixlit":
            return e.v, "fix"
        if e.k == "elref" and e.name in self.scene.el:
            self.s.elvals.add(e.name)
            return self.element(e, e.line), "el"
        if e.k == "none":
            return -1, "el"
        if e.k == "name":
            r = self.look(e.name)
            if r and r[0] == "c":
                _, v, ty = self.s.consts[r[1]]
                return v, ty
            if r is None and want and want.startswith("e:") and not (self.fn and self.lookup_local(e.name)):
                m = self.enum_member(want[2:], e.name)
                if m:
                    return m[1], want
            return None
        if e.k == "member":
            en = self.enum_name(e.a.name) if e.a.k == "name" else None
            if en and not (self.fn and self.lookup_local(e.a.name)):
                m = self.enum_member(en, e.m)
                if m:
                    return m[1], "e:" + en
            return None
        if e.k == "un":
            r = self.const_eval(e.e)
            if r is None:
                return None
            v, ty = r
            if e.op == "-" and ty in ("int", "fix", "time"):
                return s32(-v), ty
            if e.op == "!" and ty in ("int", "fix", "bool"):
                return int(not v), "bool"
            if e.op == "~" and ty == "int":
                return ~v, ty
            return None
        if e.k == "bin":
            a = self.const_eval(e.a)
            b = self.const_eval(e.b, a[1] if a else None)
            if a is None and b is not None:
                a = self.const_eval(e.a, b[1])
            if a is None or b is None:
                return None
            op = e.op
            (x, ta), (y, tb) = a, b
            if op in ("&&", "||"):
                if ta in ("int", "fix", "bool") and tb in ("int", "fix", "bool"):
                    return self.int_op(op, x, y), "bool"
                return None
            if ta in ("int", "fix") and tb in ("int", "fix"):
                ty = "fix" if "fix" in (ta, tb) else "int"
                x = x << 16 if ty == "fix" and ta == "int" else x
                y = y << 16 if ty == "fix" and tb == "int" else y
                if op in ("/", "%") and y == 0:
                    self.err(e.line, "chia cho 0")
                if ty == "fix" and op == "*":
                    return (x * y) >> 16, ty
                if ty == "fix" and op == "/":
                    return (x << 16) // y if (x < 0) == (y < 0) else -((-x << 16) // y if x < 0 else (x << 16) // -y), ty
                v = self.int_op(op, x, y)
                return v, ("bool" if op in ("==", "!=", "<", "<=", ">", ">=") else ty)
            if op == "*" and {ta, tb} == {"time", "int"}:
                ty = "time"
            elif op == "/" and ta == "time" and tb == "int":
                ty = "time"
            else:
                t = ta if ta == tb else tb if (ta == "int" and self.ast_lit(e.a) and tb in ("bool", "color", "time")) \
                    else ta if (tb == "int" and self.ast_lit(e.b) and ta in ("bool", "color", "time")) else None
                if t is None:
                    return None
                if op in ("==", "!="):
                    ty = "bool"
                elif t == "time" and op in ("<", "<=", ">", ">="):
                    ty = "bool"
                elif t == "time" and op in ("+", "-", "%"):
                    ty = "time"
                elif t == "time" and op == "/":
                    ty = "int"
                else:
                    return None
            if op in ("/", "%") and y == 0:
                self.err(e.line, "chia cho 0")
            return self.int_op(op, x, y), ty
        return None

    def const_int(self, e, what):
        if isinstance(e, int):  # str without (N): the default capacity
            return e
        r = self.const_eval(e)
        if r is None or r[1] != "int":
            self.err(e.line, f"{what} phải là hằng số nguyên")
        return r[0]

    def const_ms(self, e, what):
        """A constant duration: time (500ms, 2s, 1min) or an integer (ms)."""
        r = self.const_eval(e)
        if r is None or r[1] not in ("int", "time"):
            self.err(e.line, f"{what} phải là hằng thời gian (500ms, 2s) hoặc số nguyên ms")
        return r[0]

    # ---- declarations
    def check_new_name(self, name, line, own_enum=False):
        s = self.s
        if name in s.names or name in HELPERS or (name in s.enums and not own_enum):
            self.err(line, f"tên '{name}' đã khai báo hoặc trùng hàm có sẵn")
        if name in self.scene.el:
            self.err(line, f"tên '{name}' trùng id phần tử")
        if name in (self.scene.info.get("programs") or ()):
            self.err(line, f"tên '{name}' trùng id program")

    def declare_enum(self, name, members, line, inline=False, builtin=False):
        """enum Name { a, b } (inline: the type of `param name: enum(a, b)`, named after the param). Members are
        constants 0..n-1 named "Name.a" (decode prints them so); the type is "e:Name"."""
        s = self.s
        if name in s.enums or (not inline and (name in s.names or name in HELPERS)):
            self.err(line, f"tên '{name}' đã khai báo hoặc trùng hàm có sẵn")
        if name in self.scene.el:
            self.err(line, f"tên '{name}' trùng id phần tử")
        if not members:
            self.err(line, f"enum '{name}' không có giá trị nào")
        seen = []
        for m in members:
            if m.v in seen:
                self.err(m.line, f"enum '{name}': giá trị '{m.v}' lặp")
            seen.append(m.v)
        s.enums[name] = dict(members=seen, inline=inline, builtin=builtin)
        for i, m in enumerate(seen):
            s.names[f"{name}.{m}"] = ("c", len(s.consts))
            s.consts.append((f"{name}.{m}", i, "e:" + name))

    def declare_global(self, d):
        s = self.s
        self.check_new_name(d.name, d.line)
        ann = d.ann
        aty = self.resolve_ty(ann[0], d.line) if ann and ann[0] not in ("str", "byte") else None
        if d.const and (ann is None or not ann[2]) and (ann is None or ann[0] != "str"):
            r = self.const_eval(d.init, aty) if d.init else None
            if r is None:
                self.err(d.line, "const ở mức ngoài cùng cần giá trị hằng (số, phép tính trên hằng)")
            v, ty = r
            if aty:
                v, ty = self.const_conv(v, ty, aty, d.init, d.line), aty
            s.names[d.name] = ("c", len(s.consts))
            s.consts.append((d.name, s32(v), ty))
            return
        if (ann and ann[2]) or (d.init is not None and d.init.k == "list"):  # array
            base = ann[0] if ann else "int"
            if base.startswith("e:"):  # array of enum: stored as member indexes
                base = self.resolve_ty(base, d.line)
            elif base not in ("int", "fix", "byte", "bool", "color", "el"):
                self.err(d.line, f"mảng {tyname(base)}[] chưa hỗ trợ (int, fix, byte, bool, color, el, enum)")
            items = d.init.items if d.init is not None and d.init.k == "list" else None
            if d.init is not None and items is None:
                self.err(d.line, "mảng khởi tạo bằng [a, b, ...] hằng")
            n = len(items) if ann is None or ann[1] == -1 else self.const_int(ann[1], "cỡ mảng")
            if items is not None and len(items) > n:
                self.err(d.line, f"{len(items)} giá trị cho mảng {n} phần tử")
            if not 1 <= n <= 65535:
                self.err(d.line, f"cỡ mảng {n} ngoài 1..65535")
            init = None
            if items is not None:
                vals = []
                for it in items:
                    r = self.const_eval(it, base if base != "byte" else None)
                    if r is None:
                        self.err(it.line, "giá trị khởi tạo mảng phải là hằng")
                    v, ty = r
                    if base != "fix" and ty == "fix":
                        self.err(it.line, "số lẻ trong mảng int/byte")
                    v = self.const_conv(v, ty, base, it, it.line)
                    if base == "byte" and not 0 <= v <= 255:
                        self.err(it.line, f"giá trị {v} ngoài 0..255 của mảng byte")
                    vals.append(v)
                vals += [-1 if base == "el" else 0] * (n - len(vals))
                init = len(s.data)
                s.data += bytes(vals) if base == "byte" else struct.pack(f"<{n}i", *[s32(v) for v in vals])
            if init is None and base == "el":  # el arrays start as none
                init = len(s.data)
                s.data += struct.pack(f"<{n}i", *[-1] * n)
            s.names[d.name] = ("a", len(s.arrays))
            s.arrays.append(dict(name=d.name, ty=base, n=n, init=init, line=d.line))
            return
        if ann and ann[0] == "str":
            self.strvar(d.name, ann[1], d.init, d.line, d.const, None)
            return
        if d.init is not None and d.init.k == "str":
            self.err(d.line, "biến chuỗi cần khai báo cỡ: let ten: str(24) = \"...\"")
        ty = aty or "int"
        v = -1 if ty == "el" else 0
        if d.init is not None:
            r = self.const_eval(d.init, aty)
            if r is None:
                self.err(d.line, "biến toàn cục khởi tạo bằng hằng; giá trị tính được thì gán trong init()")
            v, vty = r
            if ann is None:
                ty = vty
            v = self.const_conv(v, vty, ty, d.init, d.line)
        s.names[d.name] = ("g", len(s.globals))
        s.globals.append(dict(name=d.name, ty=ty, init=s32(v), const=d.const, ro=None))

    def strvar(self, name, capx, init_e, line, const, ro, maxcap=255):
        s = self.s
        cap = self.const_int(capx, "cỡ chuỗi")
        if not 1 <= cap <= maxcap:
            self.err(line, f"cỡ chuỗi {cap} ngoài 1..{maxcap}")
        init = b""
        if init_e is not None:
            if init_e.k != "str":
                self.err(line, "chuỗi khởi tạo bằng một hằng chuỗi")
            init = init_e.v.encode()
            if len(init) > cap:
                self.err(line, f"chuỗi khởi tạo dài hơn cỡ {cap}")
            if len(init) > MAX_STR:  # the board cuts every string value at MAX_STR (DPVM_STR_MAX)
                self.err(line, f"chuỗi dài quá {MAX_STR} byte")
        s.names[name] = ("s", len(s.strvars))
        s.strvars.append(dict(name=name, cap=cap, init=init, const=const, ro=ro))
        return cap, init

    def declare_decl(self, d):
        """param / data (docs/10 §5): script-level read-only values backed by an ordinary script slot (a global, or
        a string variable for str(N)) whose initial value is the default. Nothing new on the board: the host
        rewrites the slot (PARAMS table of .pdom 3, rts data path) and the slot's dirty bit re-runs what reads it."""
        s, kind, line = self.s, d.kind, d.line
        self.check_new_name(d.name, line, own_enum=d.ann[0] == "inline")
        base, n, _ = d.ann
        if base == "inline":
            base = "e:" + d.name  # declared in the first pass (compile_scene)
        allowed = ("int", "fix", "bool", "color", "time", "str") if kind == "param" else ("int", "fix", "bool", "str")
        if base not in allowed and not (kind == "param" and base.startswith("e:")):
            self.err(line, f"{kind} kiểu {tyname(base)} không có (có: {', '.join(allowed)}"
                     + (", enum)" if kind == "param" else ")"))
        rec = dict(kind=kind, name=d.name, label=d.label, role=d.role, range=None, stale=None, script=s.idx,
                   line=line, members=None)
        if base == "str":
            cap, init = self.strvar(d.name, n, d.init, line, False, kind, MAX_STR)  # host value: cut at MAX_STR
            rec.update(type=f"str({cap})", default=init.decode(), raw=init, slot=("s", len(s.strvars) - 1))
        else:
            ty = self.resolve_ty(base, line)
            r = self.const_eval(d.init, ty)
            if r is None:
                self.err(line, f"giá trị mặc định của {kind} '{d.name}' phải là hằng")
            v = s32(self.const_conv(r[0], r[1], ty, d.init, line))
            if d.range is not None:
                if ty not in ("int", "fix", "time"):
                    self.err(line, f"in a..b chỉ dùng cho int, fix, time (gặp {tyname(ty)})")
                lo, hi = (self.const_eval(x, ty) for x in d.range)
                if lo is None or hi is None:
                    self.err(line, "in a..b: cận phải là hằng")
                lo = s32(self.const_conv(lo[0], lo[1], ty, d.range[0], line))
                hi = s32(self.const_conv(hi[0], hi[1], ty, d.range[1], line))
                if lo > hi:
                    self.err(line, "in a..b: a lớn hơn b")
                if not lo <= v <= hi:
                    self.err(line, f"giá trị mặc định ngoài khoảng in {self.pyval(lo, ty)}..{self.pyval(hi, ty)}")
                rec["range"] = (self.pyval(lo, ty), self.pyval(hi, ty))
            s.names[d.name] = ("g", len(s.globals))
            s.globals.append(dict(name=d.name, ty=ty, init=v, const=False, ro=kind))
            en = s.enums.get(ty[2:]) if ty.startswith("e:") else None
            tname = (f"enum({', '.join(en['members'])})" if en["inline"] else ty[2:]) if en else ty
            rec.update(type=tname, default=self.pyval(v, ty), raw=v, slot=("g", len(s.globals) - 1),
                       members=list(en["members"]) if en else None)
        if d.stale is not None:
            ms = self.const_ms(d.stale, "stale T")
            if ms <= 0:
                self.err(line, "stale T: T phải lớn hơn 0")
            rec["stale"] = ms
        h = fnv(d.name.encode())
        for o in self.scene.decls:
            if o["hash"] == h:
                self.err(line, f"{kind} '{d.name}': trùng tên (hoặc trùng mã băm) với {o['kind']} '{o['name']}' "
                               f"của script {o['script']}")
        rec.update(hash=h, index=len(self.scene.decls), ty=None if base == "str" else self.resolve_ty(base, line))
        slot = (s.strvars if rec["slot"][0] == "s" else s.globals)[rec["slot"][1]]
        slot["decl"] = rec["index"]
        s.decls.append(rec)
        self.scene.decls.append(rec)

    def pyval(self, v, ty):
        """A slot value as a plain Python value of its type (declarations())."""
        if ty == "fix":
            return v / FIX_ONE
        if ty == "bool":
            return bool(v)
        if ty == "color":
            return f"#{v & 0xFFFFFF:06x}"
        if ty.startswith("e:"):
            return self.s.enums[ty[2:]]["members"][v]
        return v

    def declare_function(self, f, name):
        s = self.s
        if name in s.names or name in HELPERS or name in s.enums:
            self.err(f.line, f"tên '{name}' đã khai báo hoặc trùng hàm có sẵn")
        if name in ("on", "every", "after"):
            self.err(f.line, f"tên hàm '{name}' dành cho {name}(...) (sự kiện / hẹn giờ)")
        if len(f.params) > MAX_ARGS:
            self.err(f.line, f"hàm có tối đa {MAX_ARGS} tham số")
        params = [(p, self.resolve_ty(ty, line), line) for p, ty, line in f.params]
        fd = dict(name=name, ast=f, params=params, ret=self.resolve_ty(f.ret, f.line), anon=f.anon, idx=len(s.funcs),
                  locals=[], line=f.line, body=None, reads=set(), writes=set(), calls=set(), defers=set(), frame=False, draws=False,
                  mod=self.mod, swrite=set())
        s.funcs.append(fd)
        if not f.anon:
            s.names[name] = ("f", fd["idx"])
        return fd

    # ---- functions
    def compile_function(self, fd):
        self.fn = fd
        self.mod = fd["mod"]
        self.where = fd["mod"].where if fd["mod"] is not None else self.s.where
        self.scopes = [{}]
        for p, ty, line in fd["params"]:
            self.new_local(p, ty, line, False)
        fd["body"] = self.block(fd["ast"].body, new_scope=False)
        if fd["ret"] != "void" and not self.ends(fd["ast"].body):
            fd["body"].kids.append(N(N_RETURN, fd["ast"].body.line, kids=[N(N_CONST, fd["ast"].body.line, C_OMIT,
                                                                             cls="I")]))
        self.fn = None

    def ends(self, st):
        return st.k == "block" and st.stmts and st.stmts[-1].k == "return"

    def new_local(self, name, ty, line, const):
        if name in self.scopes[-1]:
            self.err(line, f"biến '{name}' khai báo hai lần")
        if name in HELPERS:
            self.err(line, f"biến cục bộ '{name}' trùng tên hàm có sẵn {name}(...)")
        if self.look(name) is not None or (name in self.scene.el and not self.in_module()) or self.enum_name(name):
            self.err(line, f"biến cục bộ '{name}' trùng tên toàn cục/hàm/phần tử")
        slot = len(self.fn["locals"])
        if slot >= MAX_LOCALS:
            self.err(line, f"quá {MAX_LOCALS} biến cục bộ trong một hàm")
        self.fn["locals"].append((name, ty))
        self.scopes[-1][name] = (slot, ty, const)
        return slot

    def lookup_local(self, name):
        for sc in reversed(self.scopes):
            if name in sc:
                return sc[name]
        return None

    def block(self, b, new_scope=True):
        if new_scope:
            self.scopes.append({})
        kids = [self.stmt(x) for x in b.stmts]
        if new_scope:
            self.scopes.pop()
        return N(N_BLOCK, b.line, kids=kids)

    def substmt(self, st):
        """Body of if/while/for: a block gets its own scope, a single statement too."""
        self.scopes.append({})
        r = self.stmt(st)
        self.scopes.pop()
        return r

    def cond(self, e):
        n = self.expr(e)
        if n.cls != "I":
            self.err(e.line, "điều kiện phải là số, không phải chuỗi")
        if n.ty not in ("int", "fix", "bool"):
            self.err(e.line, f"điều kiện phải là bool, gặp {tyname(n.ty)}")
        return n

    def bound(self, e, what):
        """Bound of for (i in a..b): an int expression, evaluated once before the loop (docs/10 §6.2)."""
        n = self.expr(e)
        if n.cls != "I" or n.ty != "int":
            self.err(e.line, f"{what}: cận là số nguyên")
        return n

    @staticmethod
    def fixed_bound(e):
        """The upper bound can stay in the loop condition: a constant expression or len(array) / array.length."""
        return (e.k == "call" and e.name == "len") or (e.k == "member" and e.m == "length")

    def stmt(self, st):
        k = st.k
        if k == "block":
            return self.block(st)
        if k == "local":
            ty = self.resolve_ty(st.ty, st.line) if st.ty else None
            if st.init is None:
                v = N(N_CONST, st.line, C_EL, -1, cls="I", ty="el") if ty == "el" else N(N_CONST, st.line, C_OMIT, cls="I")
                ty = ty or "int"
            else:
                v = self.expr(st.init, want=ty)
                if v.cls != "I":
                    self.err(st.line, "biến cục bộ chỉ giữ số; chuỗi khai báo ở mức ngoài cùng với str(N)")
                ty = ty or v.ty
                v = self.coerce(v, ty, st.line)
            slot = self.new_local(st.name, ty, st.line, st.const)
            return N(N_SETL, st.line, SET_LET | (SET_CONST if st.const else 0), slot, [v])
        if k == "assign":
            return self.assign(st)
        if k == "exprstmt":
            e = self.expr(st.e, stmt=True)
            return N(N_EXPR, st.line, kids=[e])
        if k == "if":
            kids = [self.cond(st.c), self.substmt(st.a)]
            if st.b is not None:
                kids.append(self.substmt(st.b))
            return N(N_IF, st.line, kids=kids)
        if k in ("while", "do"):
            c = self.cond(st.c)
            self.loops += 1
            body = self.substmt(st.body)
            self.loops -= 1
            return N(N_WHILE, st.line, kids=[c, body]) if k == "while" else N(N_DO, st.line, kids=[body, c])
        if k == "for":
            self.scopes.append({})
            init = self.stmt(st.init) if st.init else N(N_NOP, st.line)
            c = self.cond(st.c) if st.c else N(N_CONST, st.line, C_OMIT, 1, cls="I")
            step = self.stmt(st.step) if st.step else N(N_NOP, st.line)
            self.loops += 1
            body = self.substmt(st.body)
            self.loops -= 1
            self.scopes.pop()
            return N(N_FOR, st.line, kids=[init, c, step, body])
        if k == "range":
            # for (i in a..b) = for (const i = a; i < b; i++), i read-only in the body: the board's N_FOR as it is.
            # SET_CONST on the init (never written by hand: `for (const ...)` does not parse) lets decode print it back.
            # An upper bound that is neither constant nor len(array) is evaluated once, into a hidden const local
            # "@h<slot>": init is then the block { const i = a; const @h = b; } and the condition i < @h.
            what = f"for ({st.name} in a..b)"
            lo, hi = self.bound(st.lo, what), self.bound(st.hi, what)
            self.scopes.append({})
            slot = self.new_local(st.name, "int", st.line, True)
            init = N(N_SETL, st.line, SET_LET | SET_CONST, slot, [lo])
            if self.const_eval(st.hi) is None and not self.fixed_bound(st.hi):
                hslot = self.new_local(f"@h{len(self.fn['locals'])}", "int", st.line, True)
                init = N(N_BLOCK, st.line, kids=[init, N(N_SETL, st.line, SET_LET | SET_CONST, hslot, [hi])])
                hi = N(N_LOCAL, st.line, 0, hslot, cls="I")
            c = N(N_BIN, st.line, OP["<"], kids=[N(N_LOCAL, st.line, 0, slot, cls="I"), hi], cls="I", ty="bool")
            step = N(N_SETL, st.line, OP["+"] | SET_INC, slot, [N(N_CONST, st.line, C_DEC, 1, cls="I")])
            self.loops += 1
            body = self.substmt(st.body)
            self.loops -= 1
            self.scopes.pop()
            return N(N_FOR, st.line, kids=[init, c, step, body])
        if k == "each":
            # for (e, i in all(".x")) = for (const i = 0; i < len(all(".x")); i++) { const e = all(".x")[i]; ... }
            # (or over an array parameter es: the same with N_AREFL / N_AGETR)
            prm = self.array_param(st.src)
            if not self.is_all(st.src) and prm is None:
                self.err(st.line, 'for (e in ...): chỉ duyệt all(".lớp") hoặc một tham số mảng (mảng: '
                                  'for (i in 0..len(m)))')
            if prm is None:
                ai = self.array_of(st.src, st.line)
                ety, aref = "el", N(N_AREF, st.line, 0, ai, cls="R")
            else:
                ety, aref = prm[1][2:], N(N_AREFL, st.line, 0, prm[0], cls="R")
            self.scopes.append({})
            iname = st.idx or f"@i{len(self.fn['locals'])}"
            islot = self.new_local(iname, "int", st.line, True)
            init = N(N_SETL, st.line, SET_LET | SET_CONST, islot, [N(N_CONST, st.line, C_DEC, 0, cls="I")])
            hi = N(N_HELPER, st.line, 0, HELPERS["len"][0], [aref], cls="I")
            c = N(N_BIN, st.line, OP["<"], kids=[N(N_LOCAL, st.line, 0, islot, cls="I"), hi], cls="I", ty="bool")
            step = N(N_SETL, st.line, OP["+"] | SET_INC, islot, [N(N_CONST, st.line, C_DEC, 1, cls="I")])
            self.scopes.append({})
            eslot = self.new_local(st.name, ety, st.line, True)
            idx = [N(N_LOCAL, st.line, 0, islot, cls="I")]
            get = N(N_AGET, st.line, 0, ai, idx, cls="I", ty="el") if prm is None else \
                N(N_AGETR, st.line, 0, prm[0], idx, cls="I", ty=ety)
            first = N(N_SETL, st.line, SET_LET | SET_CONST, eslot, [get])
            self.loops += 1
            body = self.substmt(st.body)
            self.loops -= 1
            self.scopes.pop()
            self.scopes.pop()
            return N(N_FOR, st.line, kids=[init, c, step, N(N_BLOCK, st.line, kids=[first, body])])
        if k == "switch":
            c = self.expr(st.c)
            if c.cls != "I":
                self.err(st.c.line, "điều kiện phải là số, không phải chuỗi")
            if c.ty == "fix":
                self.err(st.line, "switch trên số fix chưa hỗ trợ")
            en = c.ty[2:] if c.ty.startswith("e:") else None
            if c.ty != "int" and not en:
                self.err(st.line, f"switch trên {tyname(c.ty)} chưa hỗ trợ (int hoặc enum)")
            self.switches += 1
            cases, seen = [], set()
            for cs in st.cases:
                if cs.v is None:
                    if None in seen:
                        self.err(cs.line, "hai nhánh default")
                    v, aux = 0, 1
                elif en:
                    r = self.const_eval(cs.v, c.ty)
                    if r is None or r[1] != c.ty:
                        self.err(cs.line, f"nhãn case phải là một giá trị của enum {en}")
                    v, aux = r[0], 0
                    if v in seen:
                        self.err(cs.line, f"case {en}.{self.s.enums[en]['members'][v]} lặp")
                else:
                    v, aux = self.const_int(cs.v, "nhãn case"), 0
                    if v in seen:
                        self.err(cs.line, f"case {v} lặp")
                seen.add(None if cs.v is None else v)
                self.scopes.append({})
                body = [self.stmt(x) for x in cs.body]
                self.scopes.pop()
                # no fallthrough (docs/10 §6.2): a case that does not end in break/return/continue gets a break.
                # An empty case (`case 1: case 2: ...`) shares the next body. The board's N_SWITCH is unchanged.
                if body and body[-1].kind not in (N_BREAK, N_RETURN, N_CONTINUE):
                    body.append(N(N_BREAK, body[-1].line))
                cases.append(N(N_CASE, cs.line, aux, s32(v), body, cls="C"))
            self.switches -= 1
            if en and None not in seen:
                miss = [m for i, m in enumerate(self.s.enums[en]["members"]) if i not in seen]
                if miss:
                    self.err(st.line, f"switch trên enum {en} thiếu trường hợp: {', '.join(miss)} "
                                      "(thêm case hoặc default)")
            return N(N_SWITCH, st.line, kids=[c] + cases)
        if k in ("break", "continue"):
            if not self.loops and not (k == "break" and self.switches):
                self.err(st.line, f"{k} nằm ngoài vòng lặp")
            return N(N_BREAK if k == "break" else N_CONTINUE, st.line)
        if k == "return":
            if st.e is None:
                if self.fn["ret"] != "void":
                    self.err(st.line, "hàm trả về số: return cần giá trị")
                return N(N_RETURN, st.line)
            if self.fn["ret"] == "void":
                self.err(st.line, "hàm không khai báo kiểu trả về (': int'/': fix') nên return không có giá trị")
            v = self.expr(st.e, want=self.fn["ret"])
            if v.cls != "I":
                self.err(st.line, "hàm chỉ trả về số")
            return N(N_RETURN, st.line, kids=[self.coerce(v, self.fn["ret"], st.line)])
        if k == "after":
            d = self.expr(st.d)
            if d.cls != "I" or d.ty not in ("int", "time"):
                self.err(st.line, "after(ms, ...): thời gian là time (500ms) hoặc số nguyên mili giây")
            fd = self.handler_fn(st.handler, 0, "after")
            self.s.n_after = MAX_AFTER
            self.fn["defers"].add(fd["idx"])  # runs later in its own frame: not a call (no recursion, depth, locals)
            return N(N_AFTER, st.line, 0, fd["idx"], [d])
        self.err(st.line, f"câu lệnh '{k}' không hợp lệ")

    def handler_fn(self, h, nparams, what):
        if h.k == "action":
            self.err(h.line, f"{what}: hành động hệ thống chỉ dùng trong on/every/after ở mức ngoài cùng")
        if h.k == "ref":
            r = self.look(h.name)
            if not r or r[0] != "f":
                self.err(h.line, f"không có hàm '{h.name}'")
            fd = self.s.funcs[r[1]]
        else:
            if any(self.lookup_local(n) for n in self.free_names(h.body)) if self.fn else False:
                self.err(h.line, "hàm => không được dùng biến cục bộ của hàm bên ngoài (không có closure)")
            fd = self.declare_function(h, f"@{len(self.s.funcs)}")
        if len(fd["params"]) not in ((nparams,) if isinstance(nparams, int) else nparams):
            self.err(h.line, f"{what}: hàm xử lý cần {nparams} tham số, có {len(fd['params'])}")
        if any(p[1] == "data" for p in fd["params"]):
            self.err(h.line, f"{what}: hàm xử lý không nhận tham số data")
        return fd

    def free_names(self, ast):
        out = set()

        def walk(x):
            if isinstance(x, A):
                if x.k == "name":
                    out.add(x.name)
                for v in x.__dict__.values():
                    walk(v)
            elif isinstance(x, (list, tuple)):
                for v in x:
                    walk(v)
        walk(ast)
        return out

    def assign(self, st):
        t, line = st.target, st.line
        op = OP[st.op] if st.op else 0
        aux = op | (SET_INC if st.inc else 0)
        if t.k == "name":
            loc = self.lookup_local(t.name)
            if loc:
                slot, ty, const = loc
                if const:
                    self.err(line, f"'{t.name}' là const")
                if ty == "str":  # writes the string the parameter refers to (a script string variable)
                    if op not in (0, OP["+"]) or st.inc:
                        self.err(line, "chuỗi chỉ có = và +=")
                    v = self.expr(st.e)
                    self.fn["swrite"].add(slot)
                    self.write("sref", 0)
                    return N(N_SETSR, line, aux, slot, [self.as_str(v, line)])
                if ty.startswith("a:") or ty == "data":
                    self.err(line, f"'{t.name}' là tham số {'mảng' if ty != 'data' else 'data'}: chỉ đọc")
                v, aux = self.assign_value(st, ty, aux)
                return N(N_SETL, line, aux, slot, [v])
            r = self.look(t.name)
            if not r:
                self.err(line, f"chưa khai báo '{t.name}'")
            if r[0] in ("g", "s"):
                ro = (self.s.globals if r[0] == "g" else self.s.strvars)[r[1]]["ro"]
                if ro == "param":
                    self.err(line, f"'{t.name}' là param: script chỉ đọc (app đổi giá trị)")
                if ro == "data":
                    self.err(line, f"'{t.name}' là data: script chỉ đọc (bên ngoài đẩy giá trị vào)")
            if r[0] == "g":
                g = self.s.globals[r[1]]
                if g["const"]:
                    self.err(line, f"'{t.name}' là const")
                self.write("g", r[1])
                v, aux = self.assign_value(st, g["ty"], aux)
                return N(N_SETG, line, aux, r[1], [v])
            if r[0] == "s":
                sv = self.s.strvars[r[1]]
                if sv["const"]:
                    self.err(line, f"'{t.name}' là const")
                if op not in (0, OP["+"]) or st.inc:
                    self.err(line, "chuỗi chỉ có = và +=")
                v = self.expr(st.e)
                self.write("s", r[1])
                return N(N_SETS, line, aux, r[1], [self.as_str(v, line)])
            self.err(line, f"không gán được cho '{t.name}'")
        if t.k == "index":
            if self.array_param(t.a) is not None:
                self.err(line, f"'{t.a.name}' là tham số mảng: chỉ đọc")
            if t.a.k != "name" or (self.look(t.a.name) or ("",))[0] != "a":
                self.err(line, "chỉ số [] chỉ dùng cho mảng khai báo ở mức ngoài cùng")
            ai = self.look(t.a.name)[1]
            if self.s.arrays[ai].get("ro"):
                self.err(line, f"{self.s.arrays[ai]['name']} chỉ đọc")
            ix = self.index(t, ai)
            self.write("a", ai)
            v, aux = self.assign_value(st, self.s.arrays[ai]["ty"], aux)
            return N(N_SETA, line, aux, ai, [ix, v])
        if t.k == "member" and self.is_scene(t.a):
            if t.a.name != "scene" or t.m != "theme":
                self.err(line, f"{t.a.name}.{t.m} chỉ đọc (gán được: scene.theme)")
            if op or st.inc:
                self.err(line, "scene.theme chỉ có phép =")
            if self.in_module():
                self.err(line, "module không đổi scene.theme")
            ty = "e:" + self.builtin_enum("scene.theme", line)
            v = self.coerce(self.expr(st.e, want=ty), ty, line)
            if self.fn is not None:
                self.fn["writes"].add(("theme", 0))
            return N(N_EXPR, line, kids=[N(N_HELPER, line, 0, HELPERS["@theme_set"][0], [v], cls="I")])
        if t.k == "member":
            if t.a.k == "name" and t.a.name == "data":
                if (self.look(t.m) or ("",))[0] in ("g", "s"):
                    self.err(line, f"'{t.m}' là data: script chỉ đọc (bên ngoài đẩy giá trị vào)")
                self.err(line, "trường dữ liệu chỉ đọc trong script (hệ thống ghi)")
            if t.a.k == "name" and self.enum_name(t.a.name) and not self.lookup_local(t.a.name):
                self.err(line, f"không gán được cho giá trị enum '{t.a.name}.{t.m}'")
            if self.el_handle(t.a):  # e.x = v / e.text = s through an el value (minor 1)
                h = self.expr(t.a, want="el")
                if h.ty != "el":
                    self.err(line, f"cần el, gặp {tyname(h.ty)}")
                if t.m == "text":
                    if op or st.inc:
                        self.err(line, ".text chỉ có phép =")
                    self.own(None, "text", line)
                    return N(N_ESETT, line, 0, 0, [h, self.as_str(self.expr(st.e), line)])
                p = self.prop(t.m, line)
                self.own(None, t.m, line)
                v, aux = self.assign_value(st, PROP_TY.get(t.m, "int"), aux)
                return N(N_ESETP, line, aux, p, [h, v])
            ei = self.element(t.a, line)
            if t.m == "text":
                if op not in (0,) or st.inc:
                    self.err(line, ".text chỉ có phép =")
                if self.scene.el[t.a.name]["kind"] != K_TEXT:
                    self.err(line, f"'{t.a.name}' không phải phần tử chữ")
                self.own(t.a.name, "text", line)
                return N(N_SETT, line, 0, ei, [self.as_str(self.expr(st.e), line)])
            p = self.prop(t.m, line)
            self.group_write(t.a.name, t.m, line)
            self.own(t.a.name, t.m, line)
            v, aux = self.assign_value(st, PROP_TY.get(t.m, "int"), aux)
            return N(N_SETP, line, aux, ei | p << 16, [v])
        self.err(line, "vế trái của phép gán không hợp lệ")

    def group_write(self, name, m, line):
        """A group (K_GROUP: draws nothing) passes only alpha and visible to its children: other writes do nothing.
        A canvas: the card has no lowering for a script driving its box (v2/compiler/cells.py), so no property."""
        if self.scene.el[name]["kind"] == K_CANVAS:
            self.err(line, f"'{name}' là canvas: card không cho script đổi {m} của canvas; vẽ khác đi trong draw()")
        if self.scene.el[name]["kind"] == K_GROUP and m not in GROUP_PROPS:
            self.err(line, f"'{name}' là nhóm (không tự vẽ): đổi {m} không có tác dụng, nhóm chỉ truyền "
                           f"{' và '.join(GROUP_PROPS)} xuống các phần tử con; đổi {m} của từng phần tử con, ví dụ "
                           f'for (e in all(".lớp")) {{ e.{m} = ...; }}')

    def assign_value(self, st, ty, aux):
        """Value node and aux (op) of an assignment to a slot of type ty."""
        v = self.expr(st.e, want=ty)
        if v.cls != "I":
            self.err(st.line, "gán chuỗi vào biến số")
        if st.op in ("%", "&", "|", "^", "<<", ">>") and (ty == "fix" or v.ty == "fix"):
            self.err(st.line, f"phép {st.op}= không dùng cho số fix")
        if st.op and (ty in ("bool", "color") or ty.startswith("e:")):
            self.err(st.line, f"phép {st.op}{st.op if st.inc else '='} không dùng cho {tyname(ty)}")
        if st.op and ty == "time":
            if st.op in ("+", "-", "%"):
                return self.coerce(v, "time", st.line), aux
            if st.op in ("*", "/") and v.ty == "int":
                return v, aux  # time *= int, time /= int: still ms
            self.err(st.line, f"phép {st.op}= trên time cần " + ("time" if st.op in "+-%" else "int"))
        if st.op in ("*", "/") and ty == "fix":
            if v.ty == "int":
                return v, aux  # fix *= int, fix /= int: plain integer op keeps the Q16.16 scale
            return v, (aux & ~0x3F) | (OP_MULQ if st.op == "*" else OP_DIVQ)
        return self.coerce(v, ty, st.line), aux

    def write(self, kind, i):
        if self.fn is not None:
            self.fn["writes"].add((kind, i))

    def read(self, dep):
        if self.fn is not None:
            self.fn["reads"].add(dep)
        if self.in_bind is not False:
            self.in_bind.add(dep)

    def element(self, a, line):
        if a.k not in ("name", "elref") or a.name not in self.scene.el:
            self.err(line, f"không có phần tử id '{getattr(a, 'name', '?')}'")
        if self.in_module():
            self.err(line, f"module không dùng id phần tử '{a.name}' (nhận tham số kiểu el)")
        if a.k == "name" and (self.lookup_local(a.name) or self.look(a.name) is not None):
            self.err(line, f"'{a.name}' vừa là biến vừa là id phần tử")
        return self.s.elem(self.scene.el[a.name]["uid"])

    def prop(self, m, line):
        if m not in PROPS:
            self.err(line, f"thuộc tính '{m}' không có (có: {', '.join(PROPS)}, text)")
        return PROPS.index(m)

    def index(self, t, ai):
        ix = self.expr(t.i)
        if ix.cls != "I" or ix.ty != "int":
            self.err(t.line, "chỉ số mảng phải là số nguyên")
        r = self.const_eval(t.i)
        n = self.s.arrays[ai]["n"]
        if r is not None and not 0 <= r[0] < n:
            self.err(t.line, f"chỉ số {r[0]} ngoài mảng '{self.s.arrays[ai]['name']}' ({n} phần tử)")
        return ix

    def num_in_str(self, n, line):
        if n.ty not in ("int", "fix", "time"):
            self.err(line, f"{tyname(n.ty)} trong chuỗi: dùng int(x)")
        return n

    def as_str(self, n, line):
        if n.cls == "T":
            return n
        if n.cls == "I":
            self.num_in_str(n, line)
            return N(N_CAT, line, 0x8000 | (1 if n.ty == "fix" else 0), kids=[n], cls="T")
        self.err(line, "cần chuỗi")

    # ---- expressions
    def expr(self, e, stmt=False, want=None):
        k, line = e.k, e.line
        if k == "num" and want == "el" and getattr(e, "hid", None) in self.scene.el:
            k, e = "elref", A("elref", line, name=e.hid)  # #abc: an element id that is also a colour
        if k == "elref":
            if e.name not in self.scene.el:
                self.err(line, f"không có phần tử id '{e.name}'")
            self.s.elvals.add(e.name)
            return N(N_CONST, line, C_EL, self.element(e, line), cls="I", ty="el")
        if k == "none":
            return N(N_CONST, line, C_EL, -1, cls="I", ty="el")
        if k == "num":
            return N(N_CONST, line, e.fmt, s32(e.v), cls="I", ty=CONST_TY.get(e.fmt, "int"))
        if k == "fixlit":
            return N(N_CONST, line, C_FIX, s32(e.v), cls="I", ty="fix")
        if k == "str":
            b = e.v.encode()
            if len(b) > MAX_STR:
                self.err(line, f"chuỗi dài quá {MAX_STR} byte")
            return N(N_STR, line, len(b), self.s.string(b), cls="T")
        if k == "list":
            self.err(line, "[...] chỉ dùng để khởi tạo mảng ở mức ngoài cùng")
        if k == "name":
            loc = self.lookup_local(e.name)
            if loc and loc[1] == "str":  # str parameter: the string it refers to
                return N(N_SLOC, line, 0, loc[0], cls="T")
            if loc and loc[1].startswith("a:"):
                self.err(line, f"'{e.name}' là mảng: dùng {e.name}[i]")
            if loc and loc[1] == "data":
                self.err(line, f"'{e.name}' là tham số data: chỉ truyền cho stale(), sys/data hoặc hàm nhận data")
            if loc:
                return N(N_LOCAL, line, 0, loc[0], cls="I", ty=loc[1])
            r = self.look(e.name)
            if r is None:
                if want and want.startswith("e:"):
                    m = self.enum_member(want[2:], e.name)
                    if m:
                        return N(N_CONST, line, C_NAMED + m[0], m[1], cls="I", ty=want)
                if e.name in HELPERS:
                    self.err(line, f"'{e.name}' là hàm có sẵn, cần gọi: {e.name}(...)")
                if e.name in self.scene.el:
                    self.err(line, f"'{e.name}' là phần tử: dùng {e.name}.x, {e.name}.text...")
                if self.enum_name(e.name):
                    self.err(line, f"'{e.name}' là kiểu enum: dùng {e.name}.<giá trị>")
                if e.name in self.native_names():
                    self.err(line, f"'{e.name}' là hàm sys/: cần gọi {e.name}(...)")
                self.err(line, f"chưa khai báo '{e.name}'")
            if r[0] == "c":
                _, v, ty = self.s.consts[r[1]]
                return N(N_CONST, line, C_NAMED + r[1], v, cls="I", ty=ty)
            if r[0] == "g":
                self.read(r[1])
                return N(N_GLOBAL, line, 0, r[1], cls="I", ty=self.s.globals[r[1]]["ty"])
            if r[0] == "s":
                self.read(len(self.s.globals) + len(self.s.arrays) + r[1])
                return N(N_SVAR, line, 0, r[1], cls="T")
            if r[0] == "a":
                self.err(line, f"'{e.name}' là mảng: dùng {e.name}[i]")
            self.err(line, f"'{e.name}' là hàm: cần gọi {e.name}(...)")
        if k == "index":
            prm = self.array_param(e.a)
            if prm is not None:  # array parameter: read-only, its length known at run time
                ix = self.expr(e.i)
                if ix.cls != "I" or ix.ty != "int":
                    self.err(e.line, "chỉ số mảng phải là số nguyên")
                return N(N_AGETR, line, 0, prm[0], [ix], cls="I", ty=prm[1][2:])
            ai = self.array_of(e.a, line)
            if not self.s.arrays[ai].get("ro"):
                self.read(len(self.s.globals) + ai)
            ty = self.s.arrays[ai]["ty"]
            return N(N_AGET, line, 0, ai, [self.index(e, ai)], cls="I", ty="int" if ty == "byte" else ty)
        if k == "member":
            if self.is_scene(e.a):
                return self.scene_member(e, line)
            if e.a.k == "name" and e.a.name == "data" and not self.lookup_local("data"):
                if self.in_module():
                    self.err(line, "module không đọc data.x (nhận giá trị qua tham số)")
                r = self.look(e.m)
                if r and r[0] in ("g", "s") and (self.s.globals if r[0] == "g" else self.s.strvars)[r[1]]["ro"] == "data":
                    return self.expr(A("name", line, name=e.m))  # data.x of a declared `data x`: alias of x
                f = self.scene.field(e.m, line, self.where)
                self.read(DEP_FIELD | f)
                return N(N_SDATA, line, 0, f, cls="T")
            en = self.enum_name(e.a.name) if e.a.k == "name" and not self.lookup_local(e.a.name) else None
            if en:
                m = self.enum_member(en, e.m)
                if m is None:
                    self.err(line, f"enum {e.a.name} không có giá trị '{e.m}' "
                                   f"(có: {', '.join(self.s.enums[en]['members'])})")
                return N(N_CONST, line, C_NAMED + m[0], m[1], cls="I", ty="e:" + en)
            if e.m == "length" and self.is_array(e.a):
                ref = self.array_arg(e.a, "len")[0]
                return N(N_HELPER, line, 1, HELPERS["len"][0], [ref], cls="I")
            if self.el_handle(e.a):  # e.x through an el value (minor 1)
                h = self.expr(e.a, want="el")
                if e.m == "text":
                    self.err(line, ".text chỉ ghi được, không đọc")
                self.read(DEP_FRAME)
                return N(N_EPROP, line, self.prop(e.m, line), 0, [h], cls="I", ty=PROP_TY.get(e.m, "int"))
            ei = self.element(e.a, line)
            if e.m == "text":
                self.err(line, ".text chỉ ghi được, không đọc")
            self.read(DEP_FRAME)
            return N(N_PROP, line, self.prop(e.m, line), ei, cls="I", ty=PROP_TY.get(e.m, "int"))
        if k == "un":
            v = self.expr(e.e)
            if v.cls != "I":
                self.err(line, f"phép {e.op} trên chuỗi")
            if e.op == "~" and v.ty == "fix":
                self.err(line, "~ không dùng cho số fix")
            if e.op == "~" and v.ty != "int":
                self.err(line, f"~ không dùng cho {tyname(v.ty)}")
            if e.op == "-" and v.ty not in ("int", "fix", "time"):
                self.err(line, f"phép - không dùng cho {tyname(v.ty)}")
            if e.op == "!" and v.ty not in ("int", "fix", "bool"):
                self.err(line, f"! cần bool, gặp {tyname(v.ty)}")
            return N(N_UN, line, {"-": U_NEG, "!": U_NOT, "~": U_BNOT}[e.op], kids=[v], cls="I",
                     ty="bool" if e.op == "!" else v.ty)
        if k == "bin":
            return self.binop(e)
        if k == "cond":
            c = self.cond(e.c)
            a, b = self.pair(e.a, e.b, want)
            if "T" in (a.cls, b.cls):
                return N(N_SCOND, line, kids=[c, self.as_str(a, line), self.as_str(b, line)], cls="T")
            a, b, ty = self.common(a, b, line, "?:")
            return N(N_COND, line, kids=[c, a, b], cls="I", ty=ty)
        if k == "call":
            return self.call(e, stmt)
        if k == "restart":
            self.err(line, "restart() là câu lệnh, không có giá trị")
        self.err(line, f"biểu thức '{k}' không hợp lệ")

    def pair(self, ea, eb, want=None):
        """Both operands; a bare enum member on one side takes the other side's enum type."""
        if self.bare(ea) and not self.bare(eb):
            b = self.expr(eb, want=want)
            return self.expr(ea, want=b.ty), b
        a = self.expr(ea, want=want)
        return a, self.expr(eb, want=a.ty if a.cls == "I" else want)

    def binop(self, e):
        line, op = e.line, e.op
        a, b = self.pair(e.a, e.b)
        if op == "+" and "T" in (a.cls, b.cls):
            kids = []
            for x in (a, b):
                if x.kind == N_CAT and not x.aux & 0x8000:
                    kids += x.kids
                elif x.kind == N_CAT:
                    kids.append(x.kids[0])
                else:
                    kids.append(self.num_in_str(x, line) if x.cls == "I" else x)
            if len(kids) > MAX_CAT:
                self.err(line, f"nối quá {MAX_CAT} phần")
            mask = sum(1 << i for i, x in enumerate(kids) if x.cls == "I" and x.ty == "fix")
            return N(N_CAT, line, mask, kids=kids, cls="T")
        if "T" in (a.cls, b.cls):
            if op in ("==", "!=") and a.cls == b.cls == "T":
                return N(N_STREQ, line, int(op == "!="), kids=[a, b], cls="I", ty="bool")
            self.err(line, f"phép {op} không dùng cho chuỗi (chỉ +, ==, !=)")
        cmp = op in ("==", "!=", "<", "<=", ">", ">=")
        if op in ("&&", "||"):
            for x in (a, b):
                if x.ty not in ("int", "fix", "bool"):
                    self.err(line, f"phép {op} cần bool, gặp {tyname(x.ty)}")
            if "fix" in (a.ty, b.ty):
                a, b = self.coerce(a, "fix", line), self.coerce(b, "fix", line)
            return N(N_BIN, line, OP[op], kids=[a, b], cls="I", ty="bool")
        if a.ty in ("int", "fix") and b.ty in ("int", "fix"):
            if "fix" in (a.ty, b.ty):
                if op in ("%", "&", "|", "^", "<<", ">>"):
                    self.err(line, f"phép {op} không dùng cho số fix")
                if op in ("*", "/") and (a.ty == "int" or b.ty == "int") and not (op == "/" and a.ty == "int"):
                    # fix * int, int * fix, fix / int: plain integer op keeps the Q16.16 scale
                    return N(N_BIN, line, OP[op], kids=[a, b], cls="I", ty="fix")
                a, b = self.coerce(a, "fix", line), self.coerce(b, "fix", line)
                o = {"*": OP_MULQ, "/": OP_DIVQ}.get(op, OP[op])
                return N(N_BIN, line, o, kids=[a, b], cls="I", ty="bool" if cmp else "fix")
            if op in ("/", "%"):
                self.div0(e)
            return N(N_BIN, line, OP[op], kids=[a, b], cls="I", ty="bool" if cmp else "int")
        # bool, color, time, enum (docs/10 §6.1)
        if op == "*" and {a.ty, b.ty} == {"time", "int"}:
            ty = "time"
        elif op == "/" and a.ty == "time" and b.ty == "int":
            self.div0(e)
            ty = "time"
        else:
            a, b, t = self.common(a, b, line, f"phép {op}")
            if op in ("==", "!="):
                ty = "bool"
            elif t == "time" and cmp:
                ty = "bool"
            elif t == "time" and op in ("+", "-", "%"):
                ty = "time"
            elif t == "time" and op == "/":
                ty = "int"
            elif t == "bool" and op in ("&", "|", "^"):
                self.err(line, f"phép {op} trên bool: dùng && hoặc ||")
            else:
                self.err(line, f"phép {op} không dùng cho {tyname(t)}")
            if op in ("/", "%"):
                self.div0(e)
        return N(N_BIN, line, OP[op], kids=[a, b], cls="I", ty=ty)

    def div0(self, e):
        r = self.const_eval(e.b)
        if r is not None and r[0] == 0:
            self.err(e.line, "chia cho 0")

    def call(self, e, stmt):
        line, name = e.line, e.name
        if name in ("int", "fix") and not self.lookup_local(name):
            if len(e.args) != 1:
                self.err(line, f"{name}(x) nhận 1 tham số")
            v = self.expr(e.args[0])
            if v.cls != "I":
                self.err(line, f"{name}() của chuỗi: dùng num(s)")
            if v.ty not in ("int", "fix"):
                if name == "fix":
                    self.err(line, f"fix() của {tyname(v.ty)}: dùng fix(int(x))")
                return N(N_UN, line, U_CAST, kids=[v], cls="I", ty="int")  # bool/color/time/enum -> int
            return N(N_UN, line, U_FIX if name == "fix" else U_INT, kids=[v], cls="I", ty=name)
        if name in self.native_names() and not self.lookup_local(name):
            return self.native(e, stmt)
        if name == "go" and self.look(name) is None:
            if len(e.args) != 1:
                self.err(line, "go(id) nhận 1 tham số: id của một program")
            if not stmt:
                self.err(line, "go() không trả về giá trị")
            if self.in_module():
                self.err(line, "module không gọi go()")
            ty = "e:" + self.builtin_enum("scene.program", line)
            v = self.expr(e.args[0], want=ty)
            if v.ty != ty:
                self.err(line, f"go(): cần id của một program (có: {', '.join(self.s.enums[ty[2:]]['members'])})")
            if self.fn is not None:
                self.fn["writes"].add(("go", 0))
            return N(N_HELPER, line, 0, HELPERS["go"][0], [v], cls="I")
        if name == "all" and self.look(name) is None:
            self.err(line, 'all(".lớp") là mảng el: dùng all(".x")[i], len(all(".x")), for (e, i in all(".x"))')
        r = self.look(name)
        if r and r[0] == "f":
            fd = self.s.funcs[r[1]]
            if len(e.args) != len(fd["params"]):
                self.err(line, f"hàm '{name}' cần {len(fd['params'])} tham số, gọi với {len(e.args)}")
            if fd["ret"] == "void" and not stmt:
                self.err(line, f"hàm '{name}' không trả về giá trị")
            kids = []
            for j, ((pn, pty, _), a) in enumerate(zip(fd["params"], e.args)):
                if pty == "str":
                    kids.append(self.str_arg(a, fd, j, name, pn))
                elif pty.startswith("a:"):
                    kids.append(self.array_ref_arg(a, pty, name, pn))
                elif pty == "data":
                    kids.append(self.decl_ref(a, name))
                else:
                    kids.append(self.coerce(self.expr(a, want=pty), pty, a.line))
            if self.fn is not None:
                self.fn["calls"].add(fd["idx"])
            if self.in_bind is not False:
                self.bind_calls.add(fd["idx"])
            return N(N_CALL, line, 0, fd["idx"], kids, cls="I", ty=fd["ret"] if fd["ret"] != "void" else "int")
        if name not in HELPERS:
            for mn, tbl in NATIVES.items():
                if name in tbl and name not in HELPERS:
                    self.err(line, f"{name}() thuộc sys/{mn}: cần import {{ {name} }} from \"sys/{mn}\"")
            if name in ("on", "every"):
                self.err(line, f"{name}(...) chỉ ở mức ngoài cùng")
            if name in ("Math", "console", "ds", "game", "board"):
                self.err(line, f"'{name}' của runtime cũ chưa có; xem docs/07 mục bảng hàm có sẵn")
            self.err(line, f"không có hàm '{name}' (hàm có sẵn: "
                           f"{', '.join(sorted(h for h in HELPERS if not h.startswith('@')))})")
        hname = name  # the helper: len(string) is "@slen", pixels(xs, ys, cs, n) "@pixels_c"
        if name == "len" and len(e.args) == 1 and not self.is_array(e.args[0]):
            hname = "@slen"
        if name == "pixels" and len(e.args) == 4 and self.is_array(e.args[2]):
            hname = "@pixels_c"
        hid, sig, ret, draws, frame = HELPERS[hname]
        if len(e.args) != len(sig):
            self.err(line, f"{name}() cần {len(sig)} tham số, gọi với {len(e.args)}")
        if ret == "V" and not stmt:
            self.err(line, f"{name}() không trả về giá trị")
        if draws:
            if self.s.canvas is None:
                self.err(line, f"{name}() vẽ vào canvas, nhưng script này không gắn với <canvas> (for=\"id\")")
            if self.in_bind is not False:
                self.err(line, f"{name}() không dùng trong biểu thức liên kết")
            if self.fn is not None:
                self.fn["draws"] = True
        if frame:
            self.read(DEP_FRAME)
        if name in ("rand", "seed") and self.fn is not None:
            self.fn["writes"].add(("rand", 0))
        kids, nty = [], "int"
        args = [self.expr(a) if k not in "APVXQ" else None for a, k in zip(e.args, sig)]
        if "N" in sig:
            ns = [x for x, k in zip(args, sig) if k == "N"]
            for x, a in zip(ns, [a for a, k in zip(e.args, sig) if k == "N"]):
                if x.cls != "I" or x.ty not in ("int", "fix", "time"):
                    self.err(a.line, f"{name}(): tham số phải là số (int, fix, time)")
            tys = {x.ty for x in ns}
            if "time" in tys:
                bad = [x for x in ns if x.ty != "time" and not self.is_lit(x)]
                if bad:
                    self.err(line, f"{name}(): không trộn được time và {tyname(bad[0].ty)}")
                nty = "time"
            else:
                nty = "fix" if "fix" in tys else "int"
        if hname == "@slen" and args[0].cls != "T":
            self.err(line, "len(x): x là mảng hoặc chuỗi")
        prev = None  # type of the property / array element given before a V / X argument
        for j, (a, k, x) in enumerate(zip(e.args, sig, args)):
            if k == "A":
                ref, aty, ai = self.array_arg(a, name)
                if name == "setall" and (ai is None or self.s.arrays[ai].get("ro")):
                    self.err(a.line, f"{a.name if ai is None else self.s.arrays[ai]['name']} chỉ đọc")
                if name == "tiles" and aty != "byte":
                    self.err(a.line, "tiles(): bản đồ ô phải là mảng byte[]")
                if hname in ("pixels", "@pixels_c", "fills"):
                    if j < 2 and aty not in ("int", "byte"):
                        self.err(a.line, f"{name}(): {'xs' if j == 0 else 'ys'} là mảng int[] (hoặc byte[]), "
                                         f"gặp {tyname(aty)}[]")
                    if j == 2 and aty != "color":
                        self.err(a.line, f"{name}(): cs là mảng color[], gặp {tyname(aty)}[]")
                if ai is not None:
                    self.read(len(self.s.globals) + ai)
                if name == "setall":
                    self.write("a", ai)
                prev = aty
                kids.append(ref)
            elif k == "P":
                if a.k != "member" or a.m == "text":
                    self.err(a.line, f"{name}(): tham số là phần_tử.thuộc_tính, ví dụ {name}(logo.x, ...)")
                prev = PROP_TY.get(a.m, "int") if a.m in PROPS else "int"
                if self.el_handle(a.a):
                    h = self.expr(a.a, want="el")
                    if h.ty != "el":
                        self.err(a.line, f"{name}(): cần el, gặp {tyname(h.ty)}")
                    kids.append(N(N_EPREF, a.line, self.prop(a.m, a.line), 0, [h], cls="R"))
                    target = None
                else:
                    ei = self.element(a.a, a.line)
                    kids.append(N(N_PREF, a.line, self.prop(a.m, a.line), ei, cls="R"))
                    target = a.a.name
                    if name in ("tween", "anim"):
                        self.group_write(target, a.m, a.line)
                if name in ("tween", "anim"):
                    self.own(target, a.m, a.line)
                elif name == "take":
                    self.s.takes.add((target, a.m))
            elif k == "T":
                kids.append(self.as_str(x, a.line))
            elif k in "VX":
                ty = prev if k == "V" else ("int" if prev in ("fix", "byte") else prev)  # setall(fix[], v): whole v
                x = self.expr(a, want=ty)
                if x.cls != "I":
                    self.err(a.line, f"{name}(): tham số phải là số")
                if ty == "int" and x.ty == "fix":
                    self.err(a.line, f"{name}(): tham số là số nguyên, dùng int(x)")
                kids.append(self.coerce(x, ty, a.line))
            elif k in "IN":
                if x.cls != "I":
                    self.err(a.line, f"{name}(): tham số phải là số")
                if k == "I" and x.ty == "fix":
                    self.err(a.line, f"{name}(): tham số là số nguyên, dùng int(x)")
                if k == "I" and x.ty != "int":
                    self.err(a.line, f"{name}(): tham số là số nguyên, gặp {tyname(x.ty)}: dùng int(x)")
                kids.append(self.coerce(x, nty, a.line) if k == "N" else x)
            elif k == "F":
                kids.append(self.coerce(x, "fix", a.line))
            elif k == "C":
                kids.append(self.coerce(x, "color", a.line))
            elif k == "Q":
                kids.append(self.decl_ref(a, name))
            elif k == "D":
                if x.cls != "I" or x.ty not in ("int", "time"):
                    self.err(a.line, f"{name}(): thời gian là time (500ms) hoặc số nguyên ms")
                kids.append(x)
        if ret == "T":
            return N(N_HELPERT, line, 0, hid, kids, cls="T")
        return N(N_HELPER, line, 0, hid, kids, cls="I",
                 ty={"N": nty, "B": "bool", "C": "color", "F": "fix"}.get(ret, "int"))

    def str_arg(self, a, fd, j, fname, pn):
        """Argument of a str parameter: a reference (N_SREF) to a string variable or a literal, or a str parameter
        passed on. Recorded for the check that a literal / read-only string never reaches a parameter the callee
        writes (check_str_writes)."""
        loc = self.lookup_local(a.name) if a.k == "name" else None
        r = self.look(a.name) if a.k == "name" and not loc else None
        if a.k == "str":
            b = a.v.encode()
            if len(b) > MAX_STR:
                self.err(a.line, f"chuỗi dài quá {MAX_STR} byte")
            n, kind = N(N_SREF, a.line, 0, REF_LIT | len(b) << 16 | self.s.string(b), cls="I", ty="str"), ("lit", None)
        elif loc and loc[1] == "str":
            n, kind = N(N_LOCAL, a.line, 0, loc[0], cls="I", ty="str"), ("param", (self.fn["idx"], loc[0]))
        elif r and r[0] == "s":
            sv = self.s.strvars[r[1]]
            self.read(len(self.s.globals) + len(self.s.arrays) + r[1])
            ro = "const" if sv["const"] else sv["ro"]
            n, kind = N(N_SREF, a.line, 1, REF_SV | r[1], cls="I", ty="str"), (("ro", ro) if ro else ("var", None))
        else:
            self.err(a.line, f"hàm '{fname}': tham số '{pn}' kiểu str nhận tên một chuỗi (let s: str(N)), "
                             "chuỗi hằng \"...\" hoặc tham số str")
        self.s.str_calls.append((fd["idx"], j, kind, a.line, self.where, fname, pn, a.name if a.k == "name" else None))
        return n

    def array_ref_arg(self, a, pty, fname, pn):
        """Argument of an array parameter (read-only, by reference): a script array or all(".x") of the element
        type (C_ARR constant: the array index) or an array parameter passed on."""
        ety = pty[2:]
        prm = self.array_param(a)
        if prm is not None and prm[1] == pty:
            return N(N_LOCAL, a.line, 0, prm[0], cls="I", ty=pty)
        if prm is None and (self.is_all(a) or (a.k == "name" and not self.lookup_local(a.name)
                                               and (self.look(a.name) or ("",))[0] == "a")):
            ai = self.array_of(a, a.line)
            if self.s.arrays[ai]["ty"] == ety:
                if not self.s.arrays[ai].get("ro"):
                    self.read(len(self.s.globals) + ai)
                return N(N_CONST, a.line, C_ARR, ai, cls="I", ty=pty)
        self.err(a.line, f"hàm '{fname}': tham số '{pn}' là mảng {tyname(pty)}: truyền tên một mảng {tyname(pty)}"
                         + (' hoặc all(".lớp")' if ety == "el" else ""))

    def decl_ref(self, a, what):
        """A declared `data` name as an argument (stale, age, subscribe, a data parameter): its scene-wide decl
        index, or a data parameter of the function (N_LOCAL; the VM compiler inlines the function)."""
        loc = self.lookup_local(a.name) if a.k == "name" else None
        if loc and loc[1] == "data":
            return N(N_LOCAL, a.line, 0, loc[0], cls="I", ty="data")
        if self.in_module():
            self.err(a.line, f"{what}(): module không nhắc tên data của mẫu (nhận qua tham số kiểu data)")
        if a.k != "name":
            self.err(a.line, f"{what}(): tham số là tên một data đã khai báo")
        r = self.look(a.name)
        g = (self.s.globals if r[0] == "g" else self.s.strvars)[r[1]] if r and r[0] in ("g", "s") else None
        if not g or g.get("ro") != "data":
            self.err(a.line, f"{what}(): '{a.name}' không phải data đã khai báo (data {a.name}: ...)")
        return N(N_CONST, a.line, C_DECL, g["decl"], cls="I")

    def native(self, e, stmt):
        """sys/ native (docs/11): N_NATIVE val = number, kids by its fixed signature (minor 1)."""
        line, name = e.line, e.name
        num, sig, ret = self.native_names()[name]
        if len(e.args) != len(sig):
            self.err(line, f"{name}() cần {len(sig)} tham số, gọi với {len(e.args)}")
        if self.in_bind is not False and ret == "X":
            self.err(line, f"{name}() là hàm sys/ có tác dụng: không dùng trong biểu thức liên kết")
        if num == 80 and not (self.fn and self.fn["name"] == "init" and not self.in_module()):
            self.err(line, "subscribe() chỉ gọi trong init() của mẫu")
        kids = []
        for a, k in zip(e.args, sig):
            if k == "Q":
                kids.append(self.decl_ref(a, name))
            elif k == "K":
                keys = NATIVE_KEYS[num]
                if a.k != "name" or a.name not in keys:
                    self.err(a.line, f"{name}(): tham số là một trong {', '.join(keys)}")
                kids.append(N(N_CONST, a.line, C_KEY, keys.index(a.name), cls="I"))
            elif k == "T":
                kids.append(self.as_str(self.expr(a), a.line))
            elif k == "B":
                kids.append(self.coerce(self.expr(a, want="bool"), "bool", a.line))
            else:
                x = self.expr(a)
                if x.cls != "I" or x.ty != "int":
                    self.err(a.line, f"{name}(): tham số là số nguyên")
                kids.append(x)
        self.read(DEP_FRAME)  # reads the world outside: never cached
        if self.fn is not None and ret == "X":
            self.fn["writes"].add(("native", num))  # a native with an effect: not in draw()
        self.s.natives.add(num)
        return N(N_NATIVE, line, 0, num, kids, cls="I", ty={"M": "time"}.get(ret, "int"))

    # ---- bindings
    def binding(self, e, want_str, line, prop=None):
        self.in_bind = set()
        self.bind_calls = set()
        self.fn, self.scopes = None, [{}]
        self.mod = self.s.root
        pty = "int" if want_str else PROP_TY.get(prop, "int")
        n = self.expr(e, want=pty)
        deps = self.in_bind
        self.in_bind = False
        if want_str:
            n = self.as_str(n, line)
        elif n.cls != "I" or (pty == "int" and n.ty != "int"):
            self.err(line, "liên kết thuộc tính cần số nguyên (fix: dùng int(x))")
        else:
            n = self.coerce(n, pty, line)
        return n, deps, self.bind_calls


# ---------------------------------------------------------------------------------------------------- whole scene
def analyse(scr, where):
    """Per function: transitive reads/writes/frame/draws, C depth, locals need. Rejects recursion."""
    F = scr.funcs
    state = {}
    order = []

    def visit(i, path):
        if state.get(i) == 1:
            names = " -> ".join(F[j]["name"] for j in path + [i])
            raise ScriptError(f"dòng {F[i]['line']} ({where}): gọi đệ quy ({names}); board không có đệ quy")
        if state.get(i) == 2:
            return
        state[i] = 1
        for c in sorted(F[i]["calls"]):
            visit(c, path + [i])
        state[i] = 2
        order.append(i)
    for i in range(len(F)):
        visit(i, [])
    changed = True
    while changed:  # what a function (or a handler it schedules with after) reads, writes, draws: to a fixed point
        changed = False
        for f in F:
            for c in f["calls"] | f["defers"]:
                for key in ("reads", "writes", "draws"):
                    v = f[key] | F[c][key]
                    if v != f[key]:
                        f[key], changed = v, True
    for i in order:  # callees first
        f = F[i]
        f["depth"] = tree_depth(f["body"], F) + 1  # written in the function record (unchanged since 2.0)
        f["need"] = len(f["locals"]) + max([F[c]["need"] for c in f["calls"]] + [0])
        f["chain"] = max([F[c]["chain"] + 1 for c in f["calls"]] + [0])  # nested calls below f (MAX_CALLS)
        if f["chain"] > MAX_CALLS:
            raise ScriptError(f"dòng {f['line']} ({where}): hàm '{f['name']}' gọi lồng {f['chain']} tầng hàm, "
                              f"card theo tối đa {MAX_CALLS}")


def tree_depth(n, F):
    """Nesting under node n: one level per node, plus the callee's depth at CALL nodes (AFTER: no, after only
    schedules). Only written in the function record (no bound: the card does not run the tree)."""
    best = 1
    stack = [(n, 1)]
    while stack:
        x, d = stack.pop()
        best = max(best, d + (F[x.val]["depth"] if x.kind == N_CALL else 0))
        for k in x.kids:
            stack.append((k, d + 1))
    return best


def parse_ms(v):
    v = v.strip()
    return int(v[:-2]) if v.endswith("ms") else int(float(v[:-1]) * 1000) if v.endswith("s") else int(v)


# ---------------------------------------------------------------------------------------------------- modules
HERE = os.path.dirname(os.path.abspath(__file__))


def package_dirs(extra=None, file_dir=HERE):
    """Package directories, first hit wins (the same order as css.py): the `packages` argument (a path or a list),
    $LUMIX_PACKAGES (os.pathsep-separated), <file dir>/packages, $LUMIX_ROOT/lumix.dom-lib/packages,
    <file dir>/../../lumix.dom-lib/packages. <file dir> is the directory of this script.py (dom/ of
    lumix.compiler-runtime after sync, or python/ of lumix.DOMScript). Packages live only in lumix.dom-lib."""
    dirs = [extra] if isinstance(extra, str) else list(extra or [])
    dirs += [d for d in os.environ.get("LUMIX_PACKAGES", "").split(os.pathsep) if d]
    dirs.append(os.path.join(file_dir, "packages"))
    if os.environ.get("LUMIX_ROOT"):
        dirs.append(os.path.join(os.environ["LUMIX_ROOT"], "lumix.dom-lib", "packages"))
    dirs.append(os.path.join(file_dir, "..", "..", "lumix.dom-lib", "packages"))
    out = []
    for d in dirs:
        d = os.path.normpath(os.path.abspath(d))
        if os.path.isdir(d) and d not in out:
            out.append(d)
    return out


PKG_NAME = re.compile(r"^[a-z0-9-]+/[a-z0-9][a-z0-9-]*$")  # <kind>/<name>: fx/rain, lumix/motion, lab/x
PKG_VER = re.compile(r"^[0-9A-Za-z][0-9A-Za-z.+-]*$")      # "fx/rain@1.0.0": checked against lumix.json "version"


def fs_loader(base_dir=None, packages=None):
    """The default module loader: loader(spec, importer) -> (key, text).
    importer: None for a <script>, else the key of the importing module. Keys: "pkg:<name>" for a package,
    "file:<absolute path>" for a .djs file. "./x.djs" / "../x.djs" are relative to the importer: the <script>'s
    base_dir (no base_dir: refused), or the importing file's directory; a path may not leave its root (base_dir for
    the scene's files, the package directory for a package's files). A package's script is lumix.json "script"
    (default index.djs) in <dir>/<name>/, dirs as package_dirs(packages)."""
    roots, here_of = {}, {}  # key -> directory a relative import may not leave; key -> directory of its file

    def load(spec, importer):
        if spec.startswith(("./", "../")):
            if importer is None:
                if base_dir is None:
                    raise ScriptError(f'import "{spec}": cần thư mục của mẫu (base_dir) để tìm file .djs')
                here = root = os.path.abspath(base_dir)
            else:
                here, root = here_of[importer], roots[importer]
            if not spec.endswith(".djs"):
                raise ScriptError(f'import "{spec}": file module phải là .djs')
            path = os.path.normpath(os.path.join(here, spec))
            if os.path.commonpath([os.path.realpath(path), os.path.realpath(root)]) != os.path.realpath(root):
                raise ScriptError(f'import "{spec}": ra ngoài thư mục {root}')
            if not os.path.isfile(path):
                raise ScriptError(f'import "{spec}": không thấy {path}')
            key = "file:" + path
            roots[key], here_of[key] = root, os.path.dirname(path)
            with open(path, encoding="utf-8") as f:
                return key, f.read()
        name, at, ver = spec.partition("@")
        if not PKG_NAME.match(name) or (at and not PKG_VER.match(ver)):
            raise ScriptError(f'import "{spec}": tên gói là <loại>/<tên> (chữ thường, số, "-"; ví dụ fx/rain, '
                              'lumix/motion), có thể thêm @bản (fx/rain@1.0.0); file là "./x.djs"')
        dirs = package_dirs(packages)
        for d in dirs:
            meta_p = os.path.join(d, *name.split("/"), "lumix.json")
            if os.path.isfile(meta_p):
                with open(meta_p, encoding="utf-8") as f:
                    meta = json.load(f)
                if meta.get("name") != name:
                    raise ScriptError(f'import "{spec}": lumix.json của gói ghi tên "{meta.get("name")}"')
                pdir = os.path.dirname(meta_p)
                entry = os.path.normpath(os.path.join(pdir, meta.get("script", "index.djs")))
                if os.path.dirname(entry) != pdir or not os.path.isfile(entry):
                    raise ScriptError(f'import "{spec}": gói không có script ({meta.get("script", "index.djs")})')
                if at and meta.get("version") != ver:
                    raise ScriptError(f'import "{spec}": gói {name} đã cài là bản {meta.get("version")}, không phải {ver}')
                key = "pkg:" + name
                roots[key], here_of[key] = pdir, pdir
                with open(entry, encoding="utf-8") as f:
                    return key, f.read()
        raise ScriptError(f'import "{spec}": không thấy gói (tìm trong: {", ".join(dirs) or "không có thư mục"}; '
                          "đặt LUMIX_PACKAGES)")
    load.roots = roots
    return load


class Module:
    """One import unit: the <script> (root) or a .djs (package index or file). map: source name -> internal name of
    the merged script (own declarations "<tag>__name", imports: the exporter's internal name; the root keeps its
    own names). natives: sys/ names it imported."""

    def __init__(self, key, root, tag, prog, where):
        self.key, self.root, self.tag, self.prog, self.where = key, root, tag, prog, where
        self.map, self.natives, self.syms, self.exports, self.imp = {}, {}, {}, set(), {}
        self.inputs = set()


def mod_err(where, line, msg):
    raise ScriptError(f"dòng {line} ({where}): {msg}")


def load_modules(prog, where, loader, kind=None):
    """The <script>'s AST + everything it imports (depth first, in import order). Returns (root, [modules]);
    cycles, missing exports and name clashes are errors."""
    root = Module(None, True, "", prog, where)
    mods, by_key, state, tags = [], {}, {}, set()

    def syms_of(m):
        for d in m.prog:
            if d.k == "import":
                continue
            if not m.root and d.k not in ("function", "global", "enum"):
                mod_err(m.where, d.line, "module .djs chỉ có import, function, let/const, enum (sự kiện, param, data "
                                         "thuộc mẫu)")
            if m.root and getattr(d, "export", False):
                mod_err(m.where, d.line, "export chỉ dùng trong file .djs")
            nm = getattr(d, "name", None)
            if nm is None or d.k == "event":
                continue
            if not m.root:
                if nm in m.syms:
                    mod_err(m.where, d.line, f"tên '{nm}' khai báo hai lần")
                m.syms[nm] = d
                if getattr(d, "export", False):
                    if d.k == "global" and not d.const:
                        mod_err(m.where, d.line, "export let: biến mức module là riêng; export function/const/enum")
                    m.exports.add(nm)

    def resolve(m, imp):
        if imp.spec == "sys/input":
            if not m.root:
                mod_err(m.where, imp.line, "sys/input chỉ import trong <script> của mẫu")
            if kind not in ("interactive", "game"):
                mod_err(m.where, imp.line, 'sys/input chỉ dùng khi <description> có "kind: interactive" hoặc '
                                           f'"kind: game" (kind hiện tại: {kind or "không khai (sign)"})')
            for t, lt in zip(imp.names, imp.locs):
                if t.v not in INPUT:
                    mod_err(m.where, t.line, f'sys/input không có {t.v} (có: {", ".join(INPUT)})')
                if lt.v != t.v:
                    mod_err(m.where, lt.line, f"sys/input: {t.v} không đổi tên được (key(...), tap(...) là sự kiện)")
                m.inputs.add(t.v)
            return
        if imp.spec.startswith("sys/"):
            tbl = NATIVES.get(imp.spec[4:])
            if tbl is None:
                mod_err(m.where, imp.line, f'"{imp.spec}" chưa có trên runtime này (có: '
                                           f'{", ".join("sys/" + k for k in NATIVES)})')
            for t, lt in zip(imp.names, imp.locs):
                if t.v not in tbl:
                    mod_err(m.where, t.line, f'{imp.spec} không có {t.v} (có: {", ".join(tbl)})')
                if lt.v in m.natives or lt.v in m.imp:
                    mod_err(m.where, lt.line, f"'{lt.v}' import hai lần")
                m.natives[lt.v] = tbl[t.v]
            return
        try:
            key, text = loader(imp.spec, m.key)
        except ScriptError as ex:
            mod_err(m.where, imp.line, str(ex))
        except OSError as ex:
            mod_err(m.where, imp.line, f'import "{imp.spec}": {ex}')
        if state.get(key) == 1:
            mod_err(m.where, imp.line, f'vòng import: "{imp.spec}" đang được nạp')
        if key not in by_key:
            state[key] = 1
            label = key[4:] if key.startswith("pkg:") else os.path.basename(key.split(":", 1)[1])
            mm = Module(key, False, None, Parser(lex(text, 1, label), label).program(), label)
            last = key.split(":", 1)[1].replace("\\", "/").rsplit("/", 1)[-1]
            last = last[:-4] if last.endswith(".djs") else last
            base = re.sub(r"[^a-z0-9_]", "_", last.lower())
            tag, n = base or "m", 2
            while tag in tags:
                tag, n = f"{base}{n}", n + 1
            tags.add(tag)
            mm.tag = tag
            by_key[key] = mm
            mods.append(mm)
            syms_of(mm)
            for d in mm.prog:
                if d.k == "import":
                    resolve(mm, d)
            state[key] = 2
        tgt = by_key[key]
        for t, lt in zip(imp.names, imp.locs):
            if t.v not in tgt.exports:
                mod_err(m.where, t.line, f"'{t.v}' không được export từ \"{imp.spec}\"")
            if lt.v in m.imp or lt.v in m.natives or lt.v in m.syms:
                mod_err(m.where, lt.line, f"'{lt.v}' import hai lần hoặc trùng tên khai báo")
            m.imp[lt.v] = (tgt, t.v)
    syms_of(root)
    for d in prog:
        if d.k == "import":
            resolve(root, d)
    for mm in mods:  # internal names: <tag>__<name>
        for nm in mm.syms:
            mm.map[nm] = f"{mm.tag}__{nm}"
    for m in [root] + mods:
        for nm, (tgt, src) in m.imp.items():
            m.map[nm] = tgt.map[src]
    return root, mods


def refs(ast, out=None):
    """Source names an AST refers to: variables, calls, handlers, enum types in annotations."""
    out = set() if out is None else out

    def ty(t):
        if isinstance(t, str) and t.startswith("e:"):
            out.add(t[2:])

    def walk(x):
        if isinstance(x, A):
            if x.k in ("name", "call", "ref"):
                out.add(x.name)
            if x.k == "function":
                for _, t, _ in x.params:
                    ty(t)
                ty(x.ret)
            if x.k == "local":
                ty(x.ty or "")
            if x.k in ("global", "decl") and x.ann:
                ty(x.ann[0])
            for v in x.__dict__.values():
                walk(v)
        elif isinstance(x, (list, tuple)):
            for v in x:
                walk(v)
    walk(ast)
    return out


def prune_dead(root, mods):
    """if (c) with c a literal, a const (this module's or imported, with a literal value) or ! of one: only the live
    branch stays, so the dead one is neither compiled nor makes the library it calls reachable (a debug call under
    `const DEBUG = false` is not baked). A local or parameter cannot take a global's name, so no scope is needed."""
    def decl(m, nm):
        if nm in m.imp:
            m, nm = m.imp[nm]
        d = next((d for d in m.prog if d.k == "global" and d.name == nm), None)
        return m, d if d is not None and d.const and d.ann is None and d.init is not None else None

    def truth(m, x, depth=0):
        if depth > 8:
            return None
        if x.k == "num" and x.fmt in (C_DEC, C_BOOL):
            return x.v != 0
        if x.k == "un" and x.op == "!":
            t = truth(m, x.e, depth + 1)
            return None if t is None else not t
        if x.k == "name":
            tm, d = decl(m, x.name)
            return None if d is None else truth(tm, d.init, depth + 1)
        return None

    def prune(x, m):
        if isinstance(x, (list, tuple)):
            for v in x:
                prune(v, m)
        elif isinstance(x, A):
            if x.k == "if":
                t = truth(m, x.c)
                if t is not None:
                    live = x.a if t else x.b
                    for f in ("c", "a", "b"):
                        x.__dict__.pop(f, None)
                    x.k, x.stmts = "block", [] if live is None else live.stmts if live.k == "block" else [live]
            for v in list(x.__dict__.values()):
                prune(v, m)
    for m in [root] + mods:
        prune([d for d in m.prog if d.k != "import"], m)


def reachable(root, mods, extra):
    """Module declarations reachable from the <script> (its declarations, handlers) and the binding ASTs: set of
    (module key, source name)."""
    seen, todo = set(), []

    def follow(m, names):
        for n in names:
            if n in m.imp:
                tgt, src = m.imp[n]
                if (tgt.key, src) not in seen:
                    seen.add((tgt.key, src))
                    todo.append((tgt, src))
            elif not m.root and n in m.syms and (m.key, n) not in seen:
                seen.add((m.key, n))
                todo.append((m, n))
    follow(root, refs([d for d in root.prog if d.k != "import"], refs(extra)))
    while todo:
        m, n = todo.pop()
        follow(m, refs(m.syms[n]))
    return seen


def prescan_scene(c, prog):
    """Declare the scene.* constants and enums the <script> uses before anything else, in a fixed order (program,
    theme, frame enums; scene.w, scene.h, scene.frame), so that decode -> compile gives the same constant indices."""
    need = set()

    def walk(x):
        if isinstance(x, A):
            if x.k == "member" and x.a.k == "name" and x.a.name == "scene":
                need.add(x.m)
            if x.k == "call" and x.name == "go":
                need.add("program")
            if x.k == "event" and x.spec.k == "str" and (x.spec.v or "").startswith(("enter:", "leave:")):
                need.add("program")
            for t in [getattr(x, "ty", None), getattr(x, "ret", None)] + [p[1] for p in getattr(x, "params", ()) or ()] + \
                    [(getattr(x, "ann", None) or (None,))[0]]:
                if isinstance(t, str) and t.startswith("e:scene."):
                    need.add(t[8:])
            for v in x.__dict__.values():
                walk(v)
        elif isinstance(x, (list, tuple)):
            for v in x:
                walk(v)
    walk([d for d in prog if d.k != "import"])
    if need & {"program", "program_ms"} and c.scene.info.get("programs"):
        c.builtin_enum("scene.program")
    if "theme" in need and c.scene.info.get("themes"):
        c.builtin_enum("scene.theme")
    if "frame" in need:
        c.builtin_enum("scene.frame")
    W, H = c.scene.info["size"]
    for m, v, ty in (("w", W, "int"), ("h", H, "int"), ("frame", frame_of(W, H) - 1, "e:scene.frame")):
        if m in need:
            c.scene_const(f"scene.{m}", v, 0, ty)


def renamed(d, name):
    c = A(d.k, d.line)
    c.__dict__.update(d.__dict__)
    c.name = name
    return c


def declare_script(c, scr, prog, loader, binding_asts):
    """Declarations of one <script> and the modules it imports, in a fixed order that decode -> compile keeps:
    named enums (script, then reachable module enums), inline param enums, the script's declarations, then the
    reachable module consts / variables / functions (module by module, source order)."""
    root, mods = load_modules(prog, scr.where, loader, c.scene.info.get("kind"))
    scr.root, scr.mods = root, mods
    c.mod = root
    prune_dead(root, mods)
    keep = reachable(root, mods, binding_asts)
    for d in prog:
        nm = getattr(d, "name", None)
        if d.k != "import" and nm in root.map and d.k != "event":
            mod_err(scr.where, d.line, f"tên '{nm}' vừa import vừa khai báo")
    prescan_scene(c, prog)
    for d in prog:
        if d.k == "enum":
            c.declare_enum(d.name, d.members, d.line)
    for mm in mods:
        c.mod = mm
        for nm, d in mm.syms.items():
            if d.k == "enum" and (mm.key, nm) in keep:
                c.declare_enum(mm.map[nm], d.members, d.line)
    c.mod = root
    for d in prog:
        if d.k == "decl" and d.ann[0] == "inline":
            c.declare_enum(d.name, d.ann[1], d.line, inline=True)
    for d in prog:  # globals and named functions first: order of declaration does not matter for calls
        if d.k == "global":
            c.declare_global(d)
        elif d.k == "decl":
            c.declare_decl(d)
        elif d.k == "function":
            c.declare_function(d, d.name)
    for mm in mods:
        c.mod, c.where = mm, mm.where
        for nm, d in mm.syms.items():
            if (mm.key, nm) not in keep or d.k == "enum":
                continue
            if d.k == "global":
                c.declare_global(renamed(d, mm.map[nm]))
            else:
                c.declare_function(d, mm.map[nm])
    c.mod, c.where = root, scr.where


def compile_scene(elements, scripts, bindings, base_dir=None, packages=None, loader=None, scene=None):
    """elements: {dom_id: dict(uid, kind, cap, line[, classes])} in document order (kind 2 = text, 8 = canvas;
    classes: the element's class names, for all(".x"));
    scripts: [dict(src, line, where, owner_uid, canvas (dom id or None), budget, seed, sheet)];
    bindings: [dict(target dom id, prop 'text' | prop name, src expression text, line, where)].
    Modules: loader(spec, importer) -> (key, text) (see fs_loader); default fs_loader(base_dir, packages).
    scene: what the container knows (docs/10 4, 6.4, 6.5; docs/11 2.6), every key optional:
      programs: [program id] in the order of the runtime's sequence (program i+1), for go(), scene.program,
                on("enter:id") / on("leave:id");
      themes: [theme name] in THEMES order (theme 0 = default), for scene.theme;
      size: (W, H) of the panel, for scene.w / scene.h / scene.frame;
      kind: "sign" | "interactive" | "game" from <description>; None (absent) = 1.2 mode: on("key:..") /
            on("tap:..") allowed, sys/input refused;
      tracks: {(element id, prop): where} the properties a CSS track drives (one-owner rule).
    Returns (section S bytes, section E bytes, scene) ; raises ScriptError."""
    loader = loader or fs_loader(base_dir, packages)
    sc = Scene(elements)
    sc.info = dict(programs=[], themes=[], size=(192, 64), kind=None, tracks={})
    sc.info.update({k: v for k, v in (scene or {}).items() if v is not None})
    if sc.info["kind"] is not None and sc.info["kind"] not in KINDS:
        raise ScriptError(f"kind '{sc.info['kind']}' không có (có: {', '.join(KINDS)})")
    if not scripts and bindings:
        scripts = [dict(src="", line=1, where="liên kết", owner_uid=0, canvas=None, budget=None, seed=None, sheet=None)]
    asts = []
    for i, s in enumerate(scripts):
        canvas = s.get("canvas")
        if canvas is not None and (canvas not in elements or elements[canvas]["kind"] != K_CANVAS):
            raise ScriptError(f"dòng {s['line']} ({s['where']}): for=\"{canvas}\" không phải <canvas>")
        scr = Script(i, s["where"], s.get("owner_uid", 0), canvas)
        if s.get("budget") is not None:
            if not 0 <= s["budget"] <= MAX_BUDGET:
                raise ScriptError(f"dòng {s['line']} ({s['where']}): budget=\"{s['budget']}\" ngoài 0..{MAX_BUDGET} "
                                  "bước mỗi khung (trần board)")
            scr.budget = s["budget"]
        if s.get("seed") is not None:
            scr.seed = s["seed"]
        scr.sheet = s.get("sheet")
        scr.fallback = s.get("fallback", 0x400000)
        sc.scripts.append(scr)
        asts.append(Parser(lex(s["src"], s["line"], s["where"]), s["where"]).program())
    bind_asts = []
    for b in bindings:
        if b["prop"] == "text":
            e = template(b["src"], b["line"], b["where"])
        else:
            p = Parser(lex(b["src"], b["line"], b["where"]), b["where"])
            e = p.expr()
            if p.peek().k != "eof":
                p.err("thừa sau biểu thức")
        bind_asts.append(check_nest(e, b["where"]))
    comps = []
    for scr, prog in zip(sc.scripts, asts):
        c = Compiler(sc, scr)
        comps.append(c)
        declare_script(c, scr, prog, loader, bind_asts)
        for d in prog:
            if d.k == "event":
                ev = event(c, sc, scr, d)
                sc.events.append(ev)
        i = 0
        while i < len(scr.funcs):  # arrow handlers found while compiling are appended and compiled in turn
            if scr.funcs[i]["body"] is None:
                c.compile_function(scr.funcs[i])
            i += 1
        check_str_writes(scr)
        for nm, need in (("init", 0), ("update", (0, 1)), ("draw", 0)):
            r = scr.names.get(nm)
            if r and r[0] == "f":
                n = len(scr.funcs[r[1]]["params"])
                if n not in (need if isinstance(need, tuple) else (need,)):
                    raise ScriptError(f"dòng {scr.funcs[r[1]]['line']} ({scr.where}): {nm}() nhận {need} tham số")
                if any(p[1] == "data" for p in scr.funcs[r[1]]["params"]):
                    raise ScriptError(f"dòng {scr.funcs[r[1]]['line']} ({scr.where}): {nm}() không nhận tham số data")
    # bindings
    for b, e in zip(bindings, bind_asts):
        tgt = elements.get(b["target"])
        if tgt is None:
            raise ScriptError(f"dòng {b['line']} ({b['where']}): không có phần tử '{b['target']}'")
        names = Compiler(sc, sc.scripts[0]).free_names(e) | data_names(e) | refs(e)
        owners = {i for i, s in enumerate(sc.scripts) for n in names
                  if n in s.names or n in s.enums or n in s.root.map or n in s.root.natives}
        if len(owners) > 1:
            raise ScriptError(f"dòng {b['line']} ({b['where']}): biểu thức dùng biến của hai script")
        si = owners.pop() if owners else 0
        c = comps[si]
        c.where = b["where"]
        n, deps, calls = c.binding(e, b["prop"] == "text", b["line"], b["prop"])
        c.where = sc.scripts[si].where
        sc.binds.append(dict(script=si, prop=B_TEXT if b["prop"] == "text" else PROPS.index(b["prop"]),
                             uid=tgt["uid"], node=n, deps=deps, calls=calls, line=b["line"], where=b["where"]))
        if b["prop"] == "text" and tgt["kind"] != K_TEXT:
            raise ScriptError(f"dòng {b['line']} ({b['where']}): '{b['target']}' không phải phần tử chữ")
    for scr in sc.scripts:
        analyse(scr, scr.where)
    for b in sc.binds:
        F = sc.scripts[b["script"]].funcs
        for fi in b["calls"]:
            f = F[fi]
            if f["writes"] or f["draws"]:
                raise ScriptError(f"dòng {b['line']} ({b['where']}): liên kết gọi '{f['name']}' có ghi biến/vẽ; "
                                  "biểu thức liên kết phải thuần")
            b["deps"] |= f["reads"]
        chain = max([F[fi]["chain"] + 1 for fi in b["calls"]] + [0])
        if chain > MAX_CALLS:
            raise ScriptError(f"dòng {b['line']} ({b['where']}): liên kết gọi lồng {chain} tầng hàm, "
                              f"card theo tối đa {MAX_CALLS}")
    for scr in sc.scripts:
        r = scr.names.get("draw")
        if r and r[0] == "f":
            f = scr.funcs[r[1]]
            bad = [w for w in f["writes"] if w[0] != "rand"]
            if bad:
                raise ScriptError(f"dòng {f['line']} ({scr.where}): draw() không được ghi biến toàn cục "
                                  "(ghi trong update hoặc sự kiện)")
            sc.binds.append(dict(script=scr.idx, prop=B_DRAW, uid=0, node=f["idx"], deps=set(f["reads"]),
                                 calls=set(), line=f["line"], where=scr.where))
    check_owners(sc)
    sc.natives = sorted({n for scr in sc.scripts for n in scr.natives} | sc.inputs)
    sc.v1 = uses_v1(sc)
    return encode_S(sc), encode_E(sc), sc


def check_str_writes(scr):
    """A function that writes its str parameter (directly, or by passing it on to one that does) must be given a
    writable string variable there: a literal or a const / param / data string is refused at the call."""
    F = scr.funcs
    changed = True
    while changed:
        changed = False
        for callee, j, kind, *_ in scr.str_calls:
            if kind[0] == "param" and j in F[callee]["swrite"] and kind[1][1] not in F[kind[1][0]]["swrite"]:
                F[kind[1][0]]["swrite"].add(kind[1][1])
                changed = True
    for callee, j, kind, line, where, fname, pn, an in scr.str_calls:
        if j in F[callee]["swrite"] and kind[0] in ("lit", "ro"):
            what = "chuỗi hằng" if kind[0] == "lit" else f"'{an}' ({kind[1]}: chỉ đọc)"
            raise ScriptError(f"dòng {line} ({where}): hàm '{fname}' ghi vào tham số str '{pn}': không truyền {what}, "
                              "truyền tên một chuỗi ghi được (let s: str(N))")


def uses_v1(sc):
    """Does the scene need minor 1 (anything a minor-0 loader would refuse)?"""
    if sc.decls or any(e["kind"] in (EV_DECL, EV_ENTER, EV_LEAVE) for e in sc.events):
        return True
    todo = [f["body"] for scr in sc.scripts for f in scr.funcs] + [b["node"] for b in sc.binds if b["prop"] != B_DRAW]
    while todo:
        n = todo.pop()
        if n.kind in V1_KINDS or (n.kind in (N_HELPER, N_HELPERT) and n.val >= V1_HELPER) or \
                (n.kind == N_UN and n.aux == U_CAST):
            return True
        todo += n.kids
    return False


def check_owners(sc):
    """One owner per (element, property) (docs/10 6.5): script (assignment, tween), binding (bind-*, {{ }}), CSS
    track (caller). A write through an el value counts for every element any el value of that script can hold (every
    #id written in it, every all() member): conservative. take(e.prop) in the script lifts the track conflict."""
    own = {}  # (id, prop) -> {"script": (line, where), "binding": ..., "track": ...}
    for scr in sc.scripts:
        for el, prop, line, where in scr.owns:
            for i in ([el] if el is not None else sorted(scr.elvals)):
                own.setdefault((i, prop), {}).setdefault("script", (line, where, scr))
    for b in sc.binds:
        if b["prop"] == B_DRAW:
            continue
        tid = next((k for k, v in sc.el.items() if v["uid"] == b["uid"]), None)
        prop = "text" if b["prop"] == B_TEXT else PROPS[b["prop"]]
        own.setdefault((tid, prop), {}).setdefault("binding", (b["line"], b["where"], None))
    for (i, prop), where in dict(sc.info.get("tracks") or {}).items() if isinstance(sc.info.get("tracks"), dict) else \
            [(t, "CSS") for t in (sc.info.get("tracks") or ())]:
        own.setdefault((i, prop), {}).setdefault("track", (0, f"track CSS {where}", None))
    names = {"script": "script", "binding": "liên kết", "track": "track CSS"}
    for (i, prop), o in own.items():
        if "script" in o and "track" in o:
            scr = o["script"][2]
            if (i, prop) in scr.takes or ((None, prop) in scr.takes and i in scr.elvals):
                del o["track"]
        if len(o) > 1:
            (k1, (l1, w1, _)), (k2, (l2, w2, _)) = list(o.items())[:2]
            raise ScriptError(f"dòng {l1} ({w1}): {i}.{prop} có hai chủ: {names[k1]} (dòng {l1}, {w1}) và "
                              f"{names[k2]} ({'dòng ' + str(l2) + ', ' if l2 else ''}{w2}); một thuộc tính một chủ"
                              + ("; script nhận quyền từ track bằng take(...)" if "track" in o else ""))


def data_names(ast):
    """x of every data.x in an expression (a binding belongs to the script that declares `data x`)."""
    out = set()

    def walk(x):
        if isinstance(x, A):
            if x.k == "member" and x.a.k == "name" and x.a.name == "data":
                out.add(x.m)
            for v in x.__dict__.values():
                walk(v)
        elif isinstance(x, (list, tuple)):
            for v in x:
                walk(v)
    walk(ast)
    return out


def template(src, line, where):
    """'SCORE {{ score }} pts' -> AST of "SCORE " + (score) + " pts"."""
    parts, i = [], 0
    while True:
        j = src.find("{{", i)
        if j < 0:
            if src[i:]:
                parts.append(A("str", line, v=src[i:]))
            break
        if src[i:j]:
            parts.append(A("str", line, v=src[i:j]))
        k = src.find("}}", j)
        if k < 0:
            raise ScriptError(f"dòng {line} ({where}): '{{{{' chưa đóng")
        p = Parser(lex(src[j + 2:k], line, where), where)
        e = p.expr()
        if p.peek().k != "eof":
            p.err("thừa trong {{ }}")
        parts.append(e)
        i = k + 2
    if not parts:
        return A("str", line, v="")
    if len(parts) == 1:
        return parts[0]
    e = parts[0]
    if e.k != "str" and parts[1].k != "str":
        e = A("bin", line, op="+", a=A("str", line, v=""), b=e)
    for p in parts[1:]:
        e = A("bin", line, op="+", a=e, b=p)
    return e


def event(c, sc, scr, d):
    spec = d.spec
    skind = sc.info.get("kind")
    if d.kind in ("key", "tap"):  # sys/input (docs/11 2.6)
        if d.kind not in scr.root.inputs:
            c.err(d.line, f'{d.kind}(...) cần import {{ {d.kind} }} from "sys/input"')
        if d.kind == "key":
            if spec.k != "name" or spec.name not in KEYS:
                c.err(d.line, f"key(mã, hàm): mã là một trong {', '.join(KEYS)}")
            kind, param, uid = EV_KEY, KEYS[spec.name], 0
        else:
            nm = spec.name if spec.k in ("name", "elref") else getattr(spec, "hid", None)  # tap(#abc, f)
            if nm not in sc.el:
                c.err(d.line, "tap(e, hàm): e là #id của một phần tử")
            kind, param, uid = EV_TAP, 0, sc.el[nm]["uid"]
        sc.inputs.add(INPUT[d.kind])
        spec = A("str", d.line, v=None)
    elif spec.k == "str" and d.kind == "on":
        if ":" not in spec.v:
            c.err(d.line, f"sự kiện '{spec.v}' sai: key:left, tap:id, command:ten, data:ten, param:ten, enter:id")
        cat, arg = spec.v.split(":", 1)
        if cat in ("key", "tap") and skind is not None:
            c.err(d.line, f'on("{cat}:..."): dùng import {{ {cat} }} from "sys/input" và {cat}(...) '
                          "(<description> kind: interactive | game)")
        if cat in ("enter", "leave"):  # program entered / left (docs/10 4)
            en = c.builtin_enum("scene.program", d.line)
            if arg not in c.s.enums[en]["members"]:
                c.err(d.line, f"{cat}:{arg}: không có program '{arg}' (có: {', '.join(c.s.enums[en]['members'])})")
            kind, param, uid = EV_ENTER if cat == "enter" else EV_LEAVE, c.s.enums[en]["members"].index(arg) + 1, 0
        elif cat == "key":
            if arg not in KEYS:
                c.err(d.line, f"phím '{arg}' không có (có: {', '.join(KEYS)})")
            kind, param, uid = EV_KEY, KEYS[arg], 0
        elif cat == "tap":
            if arg not in sc.el:
                c.err(d.line, f"tap: không có phần tử '{arg}'")
            kind, param, uid = EV_TAP, 0, sc.el[arg]["uid"]
        elif cat == "command":
            if not arg or not all(0x21 <= ord(ch) <= 0x7E for ch in arg):
                c.err(d.line, "tên lệnh sai")
            kind, param, uid = EV_COMMAND, s32(fnv(arg.encode())), 0
        elif cat in ("ds", "change", "data", "param"):
            r = scr.names.get(arg)
            g = (scr.globals if r[0] == "g" else scr.strvars)[r[1]] if r and r[0] in ("g", "s") else None
            want = "param" if cat == "param" else "data"
            if g is not None and g.get("ro") == want:  # a declared param/data: EV_DECL (minor 1)
                kind, param, uid = EV_DECL, g["decl"], 0
            elif cat == "param":
                c.err(d.line, f"param:{arg}: không có param '{arg}' đã khai báo")
            else:  # a data field of 1.2 (`data.x` without a declaration)
                kind, param, uid = EV_CHANGE, sc.field(arg, d.line, c.where), 0
        else:
            c.err(d.line, f"loại sự kiện '{cat}' không có (key, tap, command, data, param, ds, enter, leave)")
    elif d.kind in ("every", "after"):
        param = c.const_ms(spec, f"{d.kind}(ms, ...)")
        if not 1 <= param <= 0x7FFFFFFF:
            c.err(d.line, "thời gian ngoài 1..2^31-1 ms")
        kind, uid = (EV_EVERY if d.kind == "every" else EV_AFTER), 0
    else:
        c.err(d.line, "on(\"loại:tên\", hàm)")
    ev = dict(kind=kind, script=scr.idx, param=param, uid=uid or scr.owner_uid, line=d.line, act=0, fn=0xFFFF,
              spec=spec.v if spec.k == "str" else None)
    if d.handler.k == "action":
        if d.handler.name not in ACTIONS[1:]:
            c.err(d.line, f"hành động '{d.handler.name}' không có (có: {', '.join(ACTIONS[1:])})")
        ev["act"] = ACTIONS.index(d.handler.name)
    else:
        c.fn = None
        c.scopes = [{}]
        fd = c.handler_fn(d.handler, EV_PARAMS[kind], d.kind)
        ev["fn"] = fd["idx"]
    return ev


# ---------------------------------------------------------------------------------------------------- encoding
def place(root, out, where):
    """Serialize a tree: a node's kids are contiguous and after it. Returns the root index. A node has at most 255
    kids (one byte in the 12-byte node): a longer block is written as blocks of blocks (the same statements in the
    same order; the card runs the checked tree, not these bytes, and has no such bound). Another node with more
    kids is an error with its line, not a struct.error."""
    idx = len(out)
    out.append(None)
    todo = [(root, idx)]
    while todo:
        n, i = todo.pop(0)
        kids = n.kids
        if n.kind == N_BLOCK:
            while len(kids) > 255:
                kids = [N(N_BLOCK, kids[j].line, kids=kids[j:j + 255]) for j in range(0, len(kids), 255)]
        elif len(kids) > 255:
            raise ScriptError(f"dòng {n.line} ({where}): nút có {len(kids)} con, tối đa 255")
        first = len(out) if kids else 0
        for _ in kids:
            out.append(None)
        out[i] = (n.kind, len(kids), n.line & 0xFFFF, first, n.aux & 0xFFFF, s32(n.val))
        for j, k in enumerate(kids):
            todo.append((k, first + j))
    return idx


def encode_S(sc):
    blobs = []
    for scr in sc.scripts:
        nodes = []
        funcs = bytearray()
        bodies = [place(f["body"], nodes, scr.where) for f in scr.funcs]
        bind_roots = {}
        for bi, b in enumerate(sc.binds):
            if b["script"] == scr.idx and b["prop"] != B_DRAW:
                bind_roots[bi] = place(b["node"], nodes, scr.where)
                b["root"] = bind_roots[bi]
        if len(nodes) > 65535:
            raise ScriptError(f"({scr.where}): quá 65535 nút")
        for what, n in (("biến", scr.globals), ("mảng", scr.arrays), ("biến chuỗi", scr.strvars)):
            if len(n) > 65535:
                raise ScriptError(f"({scr.where}): quá 65535 {what}")
        for f, body in zip(scr.funcs, bodies):
            funcs += struct.pack("<HBBHBBHH", body, len(f["params"]), len(f["locals"]), f["line"] & 0xFFFF,
                                 {"void": 0, "fix": 2}.get(f["ret"], 1), int(f["anon"]), f["depth"], 0)
        # debug names (decode only, the board skips them): name + type tag (tytag) + flags
        ro = lambda x: (":" + x["ro"]) if x.get("ro") else ""  # noqa: E731
        dbg = [g["name"] + tytag(g["ty"]) + (":const" if g["const"] else "") + ro(g) for g in scr.globals]
        dbg += [a["name"] + tytag(a["ty"] if a["ty"] in ("bool", "color", "el") or a["ty"].startswith("e:")
                                  else "int") + (":all" if a.get("ro") == "all" else "") for a in scr.arrays]
        dbg += [s["name"] + (":const" if s["const"] else "") + ro(s) for s in scr.strvars]
        dbg += [f"{c[0]}={c[1]}" + tytag(c[2]) + (":inline" if c[2].startswith("e:") and scr.enums[c[2][2:]]["inline"]
                                                    else "") for c in scr.consts]
        for f in scr.funcs:
            dbg.append(f["name"] + (tytag(f["ret"]) if f["ret"] not in ("void", "int", "fix") else ""))
            dbg += [n + tytag(t) for n, t in f["locals"]]
        dbgb = "\n".join(dbg).encode()
        sheet_off, sheet_len, sw, sh, tw, th = 0, 0, 0, 0, 0, 0
        if scr.sheet:
            nm, sw, sh, tw, th = scr.sheet
            nb = nm.encode()
            sheet_off, sheet_len = scr.string(nb), len(nb)
        fn = {k: scr.names[k][1] if scr.names.get(k, ("",))[0] == "f" else 0xFFFF for k in ("init", "update", "draw")}
        canvas_uid = sc.el[scr.canvas]["uid"] if scr.canvas else 0
        locals_need = max([f["need"] for f in scr.funcs] + [0])
        body = bytearray()
        for g in scr.globals:
            body += struct.pack("<i", g["init"])
        for a in scr.arrays:
            body += struct.pack("<BBHI", {"fix": 1, "byte": 2}.get(a["ty"], 0), 0, a["n"],
                                0xFFFFFFFF if a["init"] is None else a["init"])
        for s in scr.strvars:
            off = scr.string(s["init"]) if s["init"] else 0
            body += struct.pack("<HHI", s["cap"], len(s["init"]), off)
        body += funcs
        for u in scr.elems:
            body += struct.pack("<I", u)
        for n in nodes:
            body += struct.pack("<BBHHHi", *n)
        if len(scr.strings) > 65535:
            raise ScriptError(f"({scr.where}): bảng chuỗi quá 64 KB")
        tail = bytes(scr.strings) + bytes(scr.data) + dbgb
        size = SCR_HDR + len(body) + len(tail)
        hdr = struct.pack("<IHHHHHHHHHHIIIHHHBBIIIHBBHHII", size, SCR_HDR, 0, 0, len(nodes),
                          len(scr.funcs), len(scr.globals), len(scr.arrays), len(scr.strvars), len(scr.elems),
                          locals_need, len(scr.strings), len(scr.data), len(dbgb), fn["init"], fn["update"],
                          fn["draw"], scr.n_after, tw, scr.budget, scr.fallback,
                          scr.seed & 0xFFFFFFFF, sheet_off, sheet_len, th, sw, sh, scr.owner_uid, canvas_uid)
        assert len(hdr) == SCR_HDR
        blobs.append(hdr + bytes(body) + tail)
    return struct.pack("<BBHHH", S_MAJOR, MINOR_V1 if sc.v1 else S_MINOR, len(blobs), NODE, 0) + b"".join(blobs)


def encode_E(sc):
    strings = bytearray()
    fields = bytearray()
    for f in sc.fields:
        b = f.encode()
        fields += struct.pack("<IHBB", fnv(b), len(strings), len(b), FIELD_CAP)
        strings += b
    evs = bytearray()
    for e in sc.events:
        evs += struct.pack("<BBBBHIiH", e["kind"], e["script"], e["act"], 0, e["fn"], e["uid"], e["param"],
                           e["line"] & 0xFFFF)
    binds, deps = bytearray(), []
    for b in sc.binds:
        ids = sorted(b["deps"])
        node = b["node"] if b["prop"] == B_DRAW else b["root"]
        binds += struct.pack("<BBIHHHHH", b["script"], b["prop"], b["uid"], node, len(deps), len(ids),
                             b["line"] & 0xFFFF, 0)
        deps += ids
    if max(len(sc.fields), len(sc.events), len(sc.binds), len(deps)) > 65535:
        raise ScriptError("scene quá 65535 sự kiện / liên kết")
    # names for decode() only (the board skips them): element ids, then command names, one per line
    used = {u for scr in sc.scripts for u in scr.elems + [scr.owner_uid]} | {e["uid"] for e in sc.events} | \
        {b["uid"] for b in sc.binds} | {sc.el[scr.canvas]["uid"] for scr in sc.scripts if scr.canvas}
    names = "\n".join(["e:" + n for n in sorted(sc.el) if sc.el[n]["uid"] in used] +
                       ["c:" + e["spec"].split(":", 1)[1] for e in sc.events
                        if e["spec"] and e["spec"].startswith("command:")]).encode()
    hdr = struct.pack("<BBHHHHHII", E_MAJOR, MINOR_V1 if sc.v1 else E_MINOR, E_HDR1 if sc.v1 else E_HDR,
                      len(sc.fields), len(sc.events), len(sc.binds), len(deps), len(strings), len(names))
    decls = b""
    if sc.v1:
        # minor 1: n_decl u16, record size u16, reserved u32; records after the names (rt_script.c decl_t):
        # name_hash u32, script u8, type u8, flags u8, 0, slot u16, cap u16, min i32, max i32, stale_ms u32
        hdr += struct.pack("<HHI", len(sc.decls), DREC, 0)
        for d in sc.decls:
            ty = d["ty"]
            code = T_CODE["str"] if ty is None else T_CODE["enum"] if ty.startswith("e:") else T_CODE[ty]
            cap = int(d["type"][4:-1]) if ty is None else len(d["members"]) if d["members"] else 0
            lo, hi = (0, 0)
            fl = (D_PARAM if d["kind"] == "param" else 0) | (D_STR if ty is None else 0)
            if d["range"] is not None:
                fl |= D_RANGE
                lo, hi = (round(x * FIX_ONE) if ty == "fix" else x for x in d["range"])
            if d["role"]:
                fl |= (ROLES.index(d["role"]) + 1) << 2  # 0 none, 1 owner, 2 manager, 3 staff
            decls += struct.pack("<IBBBBHHiiI", d["hash"], d["script"], code, fl, 0, d["slot"][1], cap, lo, hi,
                                 d["stale"] or 0)
    return (hdr + bytes(fields) + bytes(evs) + bytes(binds) + struct.pack(f"<{len(deps)}H", *deps) + bytes(strings) +
            names + decls)


# ---------------------------------------------------------------------------------------------------- decoding + reverse
def decode_sections(S, E):
    """Bytes -> plain Python structures (independent of the compiler's objects)."""
    major, minor, n_scr, node_size, _ = struct.unpack_from("<BBHHH", S, 0)
    off, scripts = S_HDR, []
    for _ in range(n_scr):
        h = struct.unpack_from("<IHHHHHHHHHHIIIHHHBBIIIHBBHHII", S, off)
        (size, hs, _, _, nn, nf, ng, na, nsv, ne, lneed, strsz, datasz, dbgsz, fi, fu, fd, naft, tw, budget,
         fallback, seed, shoff, shlen, th, sw, sh, owner, canvas) = h
        p = off + hs
        g = list(struct.unpack_from(f"<{ng}i", S, p))
        p += 4 * ng
        arrs = [struct.unpack_from("<BBHI", S, p + 8 * i) for i in range(na)]
        p += 8 * na
        svs = [struct.unpack_from("<HHI", S, p + 8 * i) for i in range(nsv)]
        p += 8 * nsv
        fns = [struct.unpack_from("<HBBHBBHH", S, p + 12 * i) for i in range(nf)]
        p += 12 * nf
        els = list(struct.unpack_from(f"<{ne}I", S, p))
        p += 4 * ne
        nodes = [struct.unpack_from("<BBHHHi", S, p + node_size * i) for i in range(nn)]
        p += node_size * nn
        strs = S[p:p + strsz]
        data = S[p + strsz:p + strsz + datasz]
        dbg = S[p + strsz + datasz:p + strsz + datasz + dbgsz].decode().split("\n") if dbgsz else []
        scripts.append(dict(owner=owner, canvas=canvas, nodes=nodes, funcs=fns, globals=g, arrays=arrs, strvars=svs,
                            elems=els, strings=strs, data=data, dbg=dbg, init=fi, update=fu, draw=fd, budget=budget,
                            seed=seed))
        off += size
    _, eminor, hs, nfld, nev, nb, nd, strsz, namesz = struct.unpack_from("<BBHHHHHII", E, 0)
    ndecl, drec = struct.unpack_from("<HH", E, 20) if eminor >= 1 and hs >= E_HDR1 else (0, DREC)
    p = hs
    flds = [struct.unpack_from("<IHBB", E, p + FLD * i) for i in range(nfld)]
    p += FLD * nfld
    evs = [struct.unpack_from("<BBBBHIiH", E, p + EVT * i) for i in range(nev)]
    p += EVT * nev
    bds = [struct.unpack_from("<BBIHHHHH", E, p + BND * i) for i in range(nb)]
    p += BND * nb
    dps = list(struct.unpack_from(f"<{nd}H", E, p))
    p += 2 * nd
    estr = E[p:p + strsz]
    fnames = [estr[o:o + n].decode() for _, o, n, _ in flds]
    names = E[p + strsz:p + strsz + namesz].decode().split("\n") if namesz else []
    q = p + strsz + namesz
    decls = [struct.unpack_from("<IBBBBHHiiI", E, q + drec * i) for i in range(ndecl)]
    return dict(scripts=scripts, fields=fnames, events=evs, binds=bds, deps=dps, decls=decls,
                elems=[n[2:] for n in names if n.startswith("e:")], cmds=[n[2:] for n in names if n.startswith("c:")])


class Rev:
    """Tree -> source text. Names come from the debug blob; layout is canonical (comments and spacing are lost,
    structure is not)."""

    def __init__(self, D, si, uid_name, kind=None):
        self.D, self.s, self.si, self.kind = D, D["scripts"][si], si, kind
        self.uid_name = uid_name
        s = self.s
        dbg = list(s["dbg"])
        ng, na, nsv = len(s["globals"]), len(s["arrays"]), len(s["strvars"])
        tags = lambda x: x.split(":")[1:]  # noqa: E731
        ro = lambda t: "param" if "param" in t else "data" if "data" in t else None  # noqa: E731
        self.gnames = [x.split(":")[0] for x in dbg[:ng]]
        self.gty = [tag_ty(tags(x)) for x in dbg[:ng]]
        self.gconst = ["const" in tags(x) for x in dbg[:ng]]
        self.gro = [ro(tags(x)) for x in dbg[:ng]]
        self.anames = [x.split(":")[0] for x in dbg[ng:ng + na]]
        self.aty = [tag_ty(tags(x)) for x in dbg[ng:ng + na]]
        self.aall = ["all" in tags(x) for x in dbg[ng:ng + na]]
        self.snames = [x.split(":")[0] for x in dbg[ng + na:ng + na + nsv]]
        self.sconst = ["const" in tags(x) for x in dbg[ng + na:ng + na + nsv]]
        self.sro = [ro(tags(x)) for x in dbg[ng + na:ng + na + nsv]]
        rest = dbg[ng + na + nsv:]
        nconst = len(rest) - sum(1 + f[2] for f in s["funcs"])
        self.consts = rest[:nconst]
        self.cnames = [x.split("=")[0] for x in self.consts]
        self.cty = [tag_ty(x.split("=", 1)[1].split(":")[1:]) for x in self.consts]
        self.enums = {}  # enum name -> [members], inline names
        self.inline = set()
        for c, ty in zip(self.consts, self.cty):
            nm = c.split("=")[0]
            if ty.startswith("e:") and nm.startswith(ty[2:] + "."):
                self.enums.setdefault(ty[2:], []).append(nm[len(ty) - 1:])
                if ":inline" in c:
                    self.inline.add(ty[2:])
        rest = rest[nconst:]
        self.fnames, self.fret, self.lnames = [], [], []
        for f in s["funcs"]:
            self.fnames.append(rest[0].split(":")[0])
            self.fret.append(tag_ty(tags(rest[0])) if tags(rest[0]) else {0: "void", 1: "int", 2: "fix"}[f[4]])
            self.lnames.append(rest[1:1 + f[2]])
            rest = rest[1 + f[2]:]
        self.locals, self.lty = [], []

    def decl_name(self, i):
        h, si, ty, fl, _, slot, *_ = self.D["decls"][i]
        return (self.snames if fl & D_STR else self.gnames)[slot] if si == self.si else f"#decl{i}"

    def lit(self, v, ty, bare=False):
        """A slot value written back as a literal of its type."""
        if ty == "el":
            return "none" if v == -1 else "#" + self.elem(v)
        if ty == "fix":
            return fixtext(v)
        if ty == "bool":
            return "true" if v else "false"
        if ty == "color":
            return f"#{v & 0xFFFFFF:06x}"
        if ty == "time":
            return f"{v}ms"
        if ty.startswith("e:"):
            m = self.enums[ty[2:]][v]
            return m if bare or ty.startswith("e:scene.") else f"{ty[2:]}.{m}"
        return str(v)

    def tystr(self, ty, owner=None):
        if ty.startswith("e:") and ty[2:] in self.inline and ty[2:] == owner:
            return f"enum({', '.join(self.enums[ty[2:]])})"
        return tyname(ty)

    def ty_of(self, i):
        """Type of an expression node, from the names it reads (enough for a switch subject)."""
        k, n, line, first, aux, val = self.node(i)
        if k == N_LOCAL:
            return self.lty[val]
        if k == N_GLOBAL:
            return self.gty[val]
        if k == N_CONST:
            return self.cty[aux - C_NAMED] if aux >= C_NAMED else CONST_TY.get(aux, "int")
        if k == N_CALL:
            return self.fret[val]
        if k == N_AGET:
            return self.aty[val]
        if k == N_COND:
            return self.ty_of(first + 1)
        return "int"

    def node(self, i):
        return self.s["nodes"][i]

    def kids(self, i):
        k, n, line, first, aux, val = self.node(i)
        return list(range(first, first + n))

    def elem(self, e):
        return self.uid_name.get(self.s["elems"][e], f"uid{self.s['elems'][e]}")

    def string(self, off, n):
        b = self.s["strings"][off:off + n].decode()
        return '"' + b.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'

    def prec(self, i):
        k, n, line, first, aux, val = self.node(i)
        if k == N_BIN:
            return PREC[OPS[aux]]
        if k in (N_COND, N_SCOND):
            return 1
        if k == N_CAT and not aux & 0x8000:
            return PREC["+"]
        if k == N_STREQ:
            return PREC["=="]
        if k == N_UN and aux in (U_I2F,):
            return self.prec(first)
        if k == N_CAT:
            return self.prec(first)
        if k == N_UN:
            return 12
        if k == N_CONST and val < 0:
            return 12
        return 13

    def sub(self, i, p, right=False):
        s = self.expr(i)
        q = self.prec(i)
        return f"({s})" if q < p or (right and q == p) else s

    def const(self, aux, val):
        if aux >= C_NAMED:
            nm = self.cnames[aux - C_NAMED]
            return nm.rsplit(".", 1)[1] if nm.startswith("scene.") and nm.count(".") == 2 else nm
        if aux == C_HEX:
            return hex(val) if val >= 0 else f"-{hex(-val)}"
        if aux == C_COLOR:
            return f"#{val:06x}"
        if aux == C_BOOL:
            return "true" if val else "false"
        if aux == C_FIX:
            return fixtext(val)
        if aux == C_MS:
            return f"{val}ms"
        if aux == C_SEC:
            return f"{val / 1000:g}s"
        if aux == C_MIN:
            return f"{val / 60000:g}min"
        if aux == C_EL:
            return self.lit(val, "el")
        if aux == C_DECL:
            return self.decl_name(val)
        if aux == C_ARR:
            return self.anames[val]
        return str(val)

    def expr(self, i):
        k, n, line, first, aux, val = self.node(i)
        ks = self.kids(i)
        if k == N_CONST:
            return self.const(aux, val)
        if k == N_LOCAL:
            return self.locals[val]
        if k == N_GLOBAL:
            return self.gnames[val]
        if k == N_AGET:
            return f"{self.anames[val]}[{self.expr(ks[0])}]"
        if k == N_PROP:
            return f"{self.elem(val)}.{PROPS[aux]}"
        if k == N_BIN:
            op = OPS[aux].rstrip(".")
            p = PREC[OPS[aux]]
            return f"{self.sub(ks[0], p)} {op} {self.sub(ks[1], p, True)}"
        if k == N_UN:
            if aux == U_I2F:
                return self.expr(ks[0])
            if aux in (U_FIX, U_INT, U_CAST):
                return f"{'fix' if aux == U_FIX else 'int'}({self.expr(ks[0])})"
            return {U_NEG: "-", U_NOT: "!", U_BNOT: "~"}[aux] + self.sub(ks[0], 12)
        if k in (N_COND, N_SCOND):
            return f"{self.sub(ks[0], 2)} ? {self.expr(ks[1])} : {self.expr(ks[2])}"
        if k == N_CALL:
            return f"{self.fnames[val]}({', '.join(self.expr(x) for x in ks)})"
        if k == N_NATIVE:
            _, name, (num, sig, _) = NATIVE_BY_NUM[val]
            args = [NATIVE_KEYS[num][self.node(x)[5]] if c == "K" else self.expr(x) for x, c in zip(ks, sig)]
            return f"{NATIVE_LOCAL[num]}({', '.join(args)})"
        if k in (N_EPROP, N_EPREF):
            return f"{self.sub(ks[0], 13)}.{PROPS[aux]}"
        if k == N_SREF:
            return self.string(val & 0xFFFF, val >> 16 & 0xFF) if aux == 0 else self.snames[val & 0xFFFF]
        if k == N_SLOC:
            return self.locals[val]
        if k == N_AGETR:
            return f"{self.locals[val]}[{self.expr(ks[0])}]"
        if k == N_AREFL:
            return self.locals[val]
        if k == N_HELPER and HELPER_BY_ID.get(val) in SHOWN_AS:
            return f"{SHOWN_AS[HELPER_BY_ID[val]]}({', '.join(self.expr(x) for x in ks)})"
        if k == N_HELPER and HELPER_BY_ID.get(val, "").startswith("@"):
            name = HELPER_BY_ID[val]
            if name == "@theme_color":
                return f"theme.{THEME_TOKENS[self.node(ks[0])[5]]}"
            if name == "@theme_set":
                return f"scene.theme = {self.expr(ks[0])}"
            return "scene." + name[1:]
        if k in (N_HELPER, N_HELPERT):
            name = HELPER_BY_ID[val]
            if name == "len" and aux & 1:
                return f"{self.expr(ks[0])}.length"
            return f"{name}({', '.join(self.expr(x) for x in ks)})"
        if k == N_STREQ:
            return f"{self.sub(ks[0], 7)} {'!=' if aux else '=='} {self.sub(ks[1], 7, True)}"
        if k == N_STR:
            return self.string(val, aux)
        if k == N_SVAR:
            return self.snames[val]
        if k == N_SDATA:
            return f"data.{self.D['fields'][val]}"
        if k == N_CAT:
            if aux & 0x8000:
                return self.expr(ks[0])
            p = PREC["+"]
            return " + ".join(self.sub(x, p, j > 0) for j, x in enumerate(ks))
        if k == N_AREF:
            return self.anames[val]
        if k == N_PREF:
            return f"{self.elem(val)}.{PROPS[aux]}"
        return f"?{k}"

    def target(self, i):
        k, n, line, first, aux, val = self.node(i)
        if k == N_SETL:
            return self.locals[val]
        if k == N_SETG:
            return self.gnames[val]
        if k == N_SETA:
            return f"{self.anames[val]}[{self.expr(first)}]"
        if k == N_SETP:
            return f"{self.elem(val & 0xFFFF)}.{PROPS[val >> 16]}"
        if k == N_SETT:
            return f"{self.elem(val)}.text"
        if k == N_ESETP:
            return f"{self.sub(first, 13)}.{PROPS[val]}"
        if k == N_ESETT:
            return f"{self.sub(first, 13)}.text"
        if k == N_SETSR:
            return self.locals[val]
        return self.snames[val]

    def simple(self, i):
        k, n, line, first, aux, val = self.node(i)
        ks = self.kids(i)
        v = ks[-1]
        if k == N_SETL and aux & SET_LET:
            nm = self.locals[val]
            kw = "const" if aux & SET_CONST else "let"
            ty = f": {tyname(self.lty[val])}" if self.lty[val] != "int" else ""
            vk = self.node(v)
            if vk[0] == N_CONST and vk[4] == C_OMIT:
                return f"{kw} {nm}{ty}"
            return f"{kw} {nm}{ty} = {self.expr(v)}"
        op = OPS[aux & 0x3F].rstrip(".")
        if aux & SET_INC:
            return f"{self.target(i)}{op}{op}"
        return f"{self.target(i)} {op}= {self.expr(v)}" if op else f"{self.target(i)} = {self.expr(v)}"

    def stmt(self, i, ind):
        k, n, line, first, aux, val = self.node(i)
        ks = self.kids(i)
        pad = "    " * ind
        if k == N_BLOCK:
            return pad + self.block(i, ind) + "\n"
        if k in (N_SETL, N_SETG, N_SETA, N_SETP, N_SETT, N_SETS, N_ESETP, N_ESETT, N_SETSR):
            return f"{pad}{self.simple(i)};\n"
        if k == N_EXPR:
            return f"{pad}{self.expr(ks[0])};\n"
        if k == N_IF:
            out = f"{pad}if ({self.expr(ks[0])}) {self.body(ks[1], ind)}"
            while len(ks) == 3:
                e = ks[2]
                if self.node(e)[0] == N_IF:
                    ks = self.kids(e)
                    out = out.rstrip("\n") + f" else if ({self.expr(ks[0])}) {self.body(ks[1], ind)}"
                else:
                    out = out.rstrip("\n") + f" else {self.body(e, ind)}"
                    break
            return out
        if k == N_WHILE:
            return f"{pad}while ({self.expr(ks[0])}) {self.body(ks[1], ind)}"
        if k == N_DO:
            return f"{pad}do {self.body(ks[0], ind).rstrip(chr(10))} while ({self.expr(ks[1])});\n"
        each = self.each(ks) if k == N_FOR else None
        if each:  # for (e, i in all(".x"))
            e, ix, arr, rest = each
            head = f"{e}, {ix}" if not ix.startswith("@") else e
            return f"{pad}for ({head} in {arr}) {self.body(rest, ind)}"
        rng = self.range_init(ks[0]) if k == N_FOR else None
        if rng:  # for (i in a..b)
            slot, lo, hi = rng
            hi = self.kids(ks[1])[1] if hi is None else hi
            return f"{pad}for ({self.locals[slot]} in {self.expr(lo)}..{self.expr(hi)}) {self.body(ks[3], ind)}"
        if k == N_FOR:
            init = "" if self.node(ks[0])[0] == N_NOP else self.simple(ks[0])
            cn = self.node(ks[1])
            cond = "" if cn[0] == N_CONST and cn[4] == C_OMIT else self.expr(ks[1])
            step = "" if self.node(ks[2])[0] == N_NOP else self.simple(ks[2])
            return f"{pad}for ({init}; {cond}; {step}) {self.body(ks[3], ind)}"
        if k == N_SWITCH:
            out = f"{pad}switch ({self.expr(ks[0])}) {{\n"
            sty = self.ty_of(ks[0])
            for c in ks[1:]:
                ck = self.node(c)
                out += f"{pad}    " + ("default:\n" if ck[4] else f"case {self.lit(ck[5], sty)}:\n")
                body = self.kids(c)
                if len(body) > 1 and self.node(body[-1])[0] == N_BREAK:
                    body = body[:-1]  # the break the compiler adds (no fallthrough)
                for s in body:
                    out += self.stmt(s, ind + 2)
            return out + pad + "}\n"
        if k == N_BREAK:
            return pad + "break;\n"
        if k == N_CONTINUE:
            return pad + "continue;\n"
        if k == N_RETURN:
            if ks and not (self.node(ks[0])[0] == N_CONST and self.node(ks[0])[4] == C_OMIT):
                return f"{pad}return {self.expr(ks[0])};\n"
            return "" if ks else pad + "return;\n"
        if k == N_NOP:
            return pad + ";\n"
        if k == N_AFTER:
            return f"{pad}after({self.expr(ks[0])}, {self.handler(val, ind)});\n"
        return f"{pad}?{k}\n"

    def range_init(self, i):
        """for (i in a..b) init: const i = a (b in the condition), or { const i = a; const @h<n> = b; }."""
        k, n, _, first, aux, val = self.node(i)
        if k == N_SETL and aux & SET_CONST:
            return val, self.kids(i)[0], None
        if k == N_BLOCK and n == 2:
            a, b = self.node(first), self.node(first + 1)
            if a[0] == N_SETL and a[4] & SET_CONST and b[0] == N_SETL and b[4] & SET_CONST and \
                    self.locals[b[5]].startswith("@h"):
                return a[5], self.kids(first)[0], self.kids(first + 1)[0]
        return None

    def each(self, ks):
        """The for (e, i in all(".x")) shape: (e, i, all(".x"), body statement) or None."""
        init, c, _, blk = (self.node(x) for x in ks)
        if init[0] != N_SETL or not init[4] & SET_CONST or blk[0] != N_BLOCK or blk[1] != 2:
            return None
        first = self.node(blk[3])
        if first[0] != N_SETL or not first[4] & SET_CONST:
            return None
        get = self.node(self.kids(blk[3])[0])
        if get[0] == N_AGETR:  # over an array parameter
            return self.locals[first[5]], self.locals[init[5]], self.locals[get[5]], blk[3] + 1
        if get[0] != N_AGET or not self.aall[get[5]]:
            return None
        return self.locals[first[5]], self.locals[init[5]], self.anames[get[5]], blk[3] + 1

    def body(self, i, ind):
        if self.node(i)[0] == N_BLOCK:
            return self.block(i, ind) + "\n"
        return "\n" + self.stmt(i, ind + 1)

    def block(self, i, ind):
        ks = self.kids(i)
        if not ks:
            return "{}"
        return "{\n" + "".join(self.stmt(x, ind + 1) for x in ks) + "    " * ind + "}"

    def function(self, fi, ind=0):
        f = self.s["funcs"][fi]
        body, npar, nloc, line, ret, flags, depth, _ = f
        names = self.lnames[fi]
        self.locals = [x.split(":")[0] for x in names]
        self.lty = [tag_ty(x.split(":")[1:]) for x in names]
        ps = ", ".join(self.locals[j] + (f": {tyname(self.lty[j])}" if self.lty[j] != "int" else "")
                       for j in range(npar))
        r = "" if self.fret[fi] == "void" else f": {tyname(self.fret[fi])}"
        return ps, r, self.block(body, ind)

    def handler(self, fi, ind):
        f = self.s["funcs"][fi]
        if f[5] & 1:
            saved = (self.locals, self.lty)
            ps, r, b = self.function(fi, ind)
            self.locals, self.lty = saved
            return f"({ps}) => {b}"
        return self.fnames[fi]

    def program(self, si):
        s, out = self.s, []
        used = {}
        for n in s["nodes"]:  # sys/ imports, from the natives the trees call
            if n[0] == N_NATIVE:
                m, name, _ = NATIVE_BY_NUM[n[5]]
                used.setdefault(m, set()).add((n[5], name))
        for m in sorted(used):
            names = [x[1] if NATIVE_LOCAL[x[0]] == x[1] else f"{x[1]} as {NATIVE_LOCAL[x[0]]}" for x in sorted(used[m])]
            out.append(f"import {{ {', '.join(names)} }} from \"sys/{m}\";")
        done = set()
        for c, nm, ty in zip(self.consts, self.cnames, self.cty):
            v = int(c.split("=", 1)[1].split(":")[0])
            if nm.startswith("scene."):
                continue  # scene.w, scene.h, scene.program/theme/frame members: made again by the compiler
            if ty.startswith("e:") and nm.startswith(ty[2:] + "."):  # an enum member
                en = ty[2:]
                if en not in self.inline and en not in done:
                    out.append(f"enum {en} {{ {', '.join(self.enums[en])} }}")
                done.add(en)
                continue
            out.append(f"const {nm} = {self.lit(v, ty)};")
        # globals and strings in slot order, merged so that param/data come in their decl order (the decl index)
        dl = [d for d in self.D["decls"] if d[1] == si]
        gi = si_ = 0

        def glob(j):
            v, nm, ty = s["globals"][j], self.gnames[j], self.gty[j]
            if self.gro[j]:
                return f"{self.gro[j]} {nm}: {self.tystr(ty, nm)} = {self.lit(v, ty, ty[2:] == nm and ty[2:] in self.inline)}"
            kw = "const" if self.gconst[j] else "let"
            return f"{kw} {nm}{': ' + tyname(ty) if ty != 'int' else ''} = {self.lit(v, ty)}"

        def strv(j):
            cap, ln, off = s["strvars"][j]
            if self.sro[j]:
                return f"{self.sro[j]} {self.snames[j]}: str({cap}) = {self.string(off, ln)}"
            kw = "const" if self.sconst[j] else "let"
            return f"{kw} {self.snames[j]}: str({cap}){' = ' + self.string(off, ln) if ln else ''}"

        def opts(d):
            _, _, code, fl, _, slot, cap, lo, hi, stale = d
            ty = "str" if fl & D_STR else self.gty[slot]
            o = ""
            if fl & D_RANGE:
                o += f" in {self.lit(lo, ty)}..{self.lit(hi, ty)}"
            if fl >> 2 & 3:
                o += f" lock({ROLES[(fl >> 2 & 3) - 1]})"
            if stale:
                o += f" stale {stale}ms"
            return o
        for d in dl:
            if d[3] & D_STR:
                while si_ < d[5]:
                    out.append(strv(si_) + ";")
                    si_ += 1
                out.append(strv(si_) + opts(d) + ";")
                si_ += 1
            else:
                while gi < d[5]:
                    out.append(glob(gi) + ";")
                    gi += 1
                out.append(glob(gi) + opts(d) + ";")
                gi += 1
        out += [glob(j) + ";" for j in range(gi, len(s["globals"]))]
        for j, (ty, _, n, init) in enumerate(s["arrays"]):
            if self.aall[j]:
                continue  # all(".x"): made again from the call
            tn = ["int", "fix", "byte"][ty] if self.aty[j] == "int" else tyname(self.aty[j])
            if init == 0xFFFFFFFF:
                out.append(f"let {self.anames[j]}: {tn}[{n}];")
            else:
                vals = list(s["data"][init:init + n]) if ty == 2 else list(struct.unpack_from(f"<{n}i", s["data"], init))
                while vals and vals[-1] == (-1 if self.aty[j] == "el" else 0):
                    vals.pop()
                vs = ", ".join(self.lit(v, "fix" if ty == 1 else self.aty[j]) for v in vals)
                out.append(f"let {self.anames[j]}: {tn}[{n}]" + (f" = [{vs}];" if vs or tn != "el" else ";"))
        out += [strv(j) + ";" for j in range(si_, len(s["strvars"]))]
        for fi, f in enumerate(s["funcs"]):
            if f[5] & 1:
                continue
            ps, r, b = self.function(fi)
            out.append(f"\nfunction {self.fnames[fi]}({ps}){r} {b}")
        inputs = set()
        for e in self.D["events"]:
            kind, scr, act, _, fn, uid, param, line = e
            if scr != si:
                continue
            h = f'"{ACTIONS[act]}"' if act else self.handler(fn, 0)
            if kind in (EV_KEY, EV_TAP) and self.kind is not None:  # sys/input form
                arg = [k for k, v in KEYS.items() if v == param][0] if kind == EV_KEY else \
                    "#" + str(self.uid_name.get(uid, uid))
                out.append(f"{'key' if kind == EV_KEY else 'tap'}({arg}, {h});")
                inputs.add("key" if kind == EV_KEY else "tap")
                continue
            if kind in (EV_ENTER, EV_LEAVE):
                pid = self.enums["scene.program"][param - 1]
                out.append(f'on("{"enter" if kind == EV_ENTER else "leave"}:{pid}", {h});')
                continue
            if kind == EV_KEY:
                spec = '"key:' + [k for k, v in KEYS.items() if v == param][0] + '"'
            elif kind == EV_TAP:
                spec = f'"tap:{self.uid_name.get(uid, uid)}"'
            elif kind == EV_COMMAND:
                spec = '"command:' + self.cmd_names.get(param & 0xFFFFFFFF, f"#{param & 0xFFFFFFFF:08x}") + '"'
            elif kind == EV_CHANGE:
                spec = f'"ds:{self.D["fields"][param]}"'
            elif kind == EV_DECL:
                spec = f'"{"param" if self.D["decls"][param][3] & D_PARAM else "data"}:{self.decl_name(param)}"'
            else:
                out.append(f"{'every' if kind == EV_EVERY else 'after'}({param}, {h});")
                continue
            out.append(f"on({spec}, {h});")
        if inputs:
            out.insert(0, f"import {{ {', '.join(sorted(inputs))} }} from \"sys/input\";")
        return "\n".join(out) + "\n"


def fixtext(v):
    s = "-" if v < 0 else ""
    v = abs(v)
    ip, fp = v >> 16, v & 0xFFFF
    for d in range(1, 6):  # shortest decimal that maps back to the same Q16.16 value
        t = f"{ip + fp / 65536:.{d}f}"
        if round(float(t) * 65536) == v:
            return s + t
    return s + f"{ip + fp / 65536:.6f}"


def reverse(S, E, uid_name=None, cmd_names=None, src_dom=None, kind=None):
    """Section bytes -> one source text per script + bindings as 'id.prop = expr' lines. Names default to the
    ones stored in E (element ids, command names). kind: the scene's <description> kind (not in the bytes); given,
    key/tap events print as sys/input key()/tap()."""
    D = decode_sections(S, E)
    uid_name = uid_name or {fnv(n.encode()): n for n in D["elems"]}
    cmd_names = cmd_names or D["cmds"]
    outs = []
    for si in range(len(D["scripts"])):
        r = Rev(D, si, uid_name, kind)
        r.cmd_names = {fnv(n.encode()): n for n in (cmd_names or [])}
        outs.append(r.program(si))
    binds = []
    for b in D["binds"]:
        si, prop, uid, node, d0, dn, line, _ = b
        if prop == B_DRAW:
            continue
        r = Rev(D, si, uid_name)
        r.locals = []
        if prop == B_TEXT:  # back to the template form it was written in
            k, n, _, first, aux, val = r.node(node)
            parts = range(first, first + n) if k == N_CAT and not aux & 0x8000 else [node]
            e = "".join(r.s["strings"][r.node(x)[5]:r.node(x)[5] + r.node(x)[4]].decode() if r.node(x)[0] == N_STR
                        else "{{ " + r.expr(x) + " }}" for x in parts)
        else:
            e = r.expr(node)
        binds.append((uid_name.get(uid, uid), "text" if prop == B_TEXT else PROPS[prop], e))
    return outs, binds


# ---------------------------------------------------------------------------------------------------- .dom reading
VOID = {"meta", "img", "br", "hr", "source", "input", "param", "effect", "border", "key"}
NAMES_C = {"black": 0x000000, "white": 0xFFFFFF, "red": 0xFF0000, "green": 0x008000, "blue": 0x0000FF,
           "yellow": 0xFFFF00, "gold": 0xFFD700, "orange": 0xFFA500, "gray": 0x808080, "grey": 0x808080}


class Dom(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = dict(tag="#root", attrs={}, line=0, kids=[], text="", tline=0)
        self.stack = [self.root]

    def handle_starttag(self, tag, attrs):
        n = dict(tag=tag, attrs={k: (v if v is not None else "") for k, v in attrs}, line=self.getpos()[0], kids=[],
                 text="", tline=0)
        self.stack[-1]["kids"].append(n)
        if tag not in VOID:
            self.stack.append(n)

    def handle_startendtag(self, tag, attrs):
        self.stack[-1]["kids"].append(dict(tag=tag, attrs={k: (v if v is not None else "") for k, v in attrs},
                                           line=self.getpos()[0], kids=[], text="", tline=0))

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if self.stack[-1]["tag"] != tag:
            raise ScriptError(f"dòng {self.getpos()[0]}: </{tag}> không khớp <{self.stack[-1]['tag']}>")
        self.stack.pop()

    def handle_data(self, data):
        n = self.stack[-1]
        if not n["text"]:
            n["tline"] = self.getpos()[0]
        n["text"] += data


def colour(v, where):
    v = v.strip().lower()
    if v in NAMES_C:
        return NAMES_C[v]
    if v.startswith("#") and len(v) in (4, 7):
        h = v[1:] if len(v) == 7 else "".join(c * 2 for c in v[1:])
        return int(h, 16)
    raise ScriptError(f"{where}: màu '{v}' không hỗ trợ")


def style(n):
    out = {}
    for d in n["attrs"].get("style", "").split(";"):
        if ":" in d:
            k, v = d.split(":", 1)
            out[k.strip().lower()] = v.strip()
    return out


def find(n, tag):
    for k in n["kids"]:
        if k["tag"] == tag:
            yield k
        yield from find(k, tag)


def read_dom(src, strict=True):
    """Stand-in for the container: elements in document order, uid = FNV-1a 32 of the id (as dom/prepare.py and
    rtl_uid), scripts and bindings. Returns (W, H, elements list, scripts, bindings).
    strict=False (the container brings the real element table): tags and boxes outside this stand-in's subset are
    skipped instead of refused; only ids, `{{ }}`, bind-* and <script> matter then."""
    p = Dom()
    p.feed(src)
    p.close()
    hw = [m for m in find(p.root, "meta") if "hardware" in m["attrs"]]
    W, H = (int(hw[0]["attrs"]["width"]), int(hw[0]["attrs"]["height"])) if hw else (192, 64)
    prog = next(find(p.root, "program"), None)
    tpl = next(find(prog, "template"), None) if prog else None
    if tpl is None:
        raise ScriptError("thiếu <program><template>")
    els, n_el = [], 0
    bindings = []
    for area in tpl["kids"]:
        where = f"dòng {area['line']} <{area['tag']}>"
        if area["tag"] != "area":
            raise ScriptError(f"{where}: chỉ có <area> trong template")
        try:
            x, y, w, h = (int(v) for v in area["attrs"]["rect"].split(","))
        except (KeyError, ValueError):
            if strict:
                raise ScriptError(f"{where}: rect=\"x,y,w,h\" cần cho bản thử script") from None
            x = y = w = h = 0
        st = style(area)
        n_el += 1
        name = area["attrs"].get("id", f"area{n_el}")
        base = dict(x=x, y=y, w=w, h=h, z=int(area["attrs"].get("z", "0")), alpha=255, color=0, cap=0, text="",
                    hidden="hidden" in area["attrs"], line=area["line"])
        els.append(dict(base, uid=fnv(name.encode()), name=name, kind=1 if "background" in st else 5,
                        color=colour(st["background"], where) if "background" in st else 0,
                        classes=area["attrs"].get("class", "").split()))
        todo = list(area["kids"])
        while todo:
            c = todo.pop(0)
            n_el += 1
            cw = f"dòng {c['line']} <{c['tag']}>"
            cs = style(c)
            name = c["attrs"].get("id", f"{c['tag']}{n_el}")
            e = dict(base, uid=fnv(name.encode()), name=name, line=c["line"], classes=c["attrs"].get("class", "").split())
            if c["tag"] in ("p", "span", "div", "h1", "h2", "h3"):
                text = " ".join(c["text"].split())
                bound = "{{" in text
                cap = max(len(text), int(c["attrs"].get("max", "0")), FIELD_CAP if bound else 1)
                e.update(kind=K_TEXT, cap=min(cap, 255), text="" if bound else text,
                         color=colour(cs.get("color", "#ffffff"), cw), sy=-((h - 8) // 2) if h > 8 else 0)
                if bound:
                    bindings.append(dict(target=e["name"], prop="text", src=text, line=c["tline"] or c["line"],
                                         where=f"#{e['name']}"))
            elif c["tag"] == "canvas":
                e.update(kind=K_CANVAS, color=colour(cs.get("background", "#000000"), cw))
                sheet = c["attrs"].get("sheet")
                if sheet:
                    sw, sh = (int(v) for v in c["attrs"]["sheet-size"].split("x"))
                    tw, th = (int(v) for v in c["attrs"].get("tile", "8x8").split("x"))
                    e["sheet"] = (sheet, sw, sh, tw, th)
            elif strict:
                raise ScriptError(f"{cw}: thẻ <{c['tag']}> ngoài tập con của bản thử script")
            else:
                e.update(kind=0)
                if c["tag"] == "area":  # nested area (container mode): its {{ }} and bind-* count, in document order
                    todo[:0] = c["kids"]
            for k, v in c["attrs"].items():
                if k.startswith("bind-"):
                    prop = k[5:].replace("-", "_")
                    if prop not in PROPS:
                        raise ScriptError(f"{cw}: bind-{k[5:]}: thuộc tính không có")
                    bindings.append(dict(target=e["name"], prop=prop, src=v, line=c["line"], where=f"#{e['name']}"))
            els.append(e)
    for i, e in enumerate(els):
        e["order"] = i
    for rank, e in enumerate(sorted(els, key=lambda e: (e["z"], e["order"]))):
        e["zr"] = rank
    byname = {}
    for e in els:
        if e["name"] in byname:
            raise ScriptError(f"dòng {e['line']}: id '{e['name']}' lặp")
        byname[e["name"]] = e
    scripts = []
    for s in find(prog, "script"):
        tgt = s["attrs"].get("for")
        where = f"<script for=\"{tgt}\">" if tgt else "<script>"
        owner = byname[tgt]["uid"] if tgt in byname else 0
        sc = dict(src=s["text"], line=s["tline"] or s["line"], where=where, owner_uid=owner, canvas=tgt,
                  budget=int(s["attrs"]["budget"]) if "budget" in s["attrs"] else None,
                  seed=int(s["attrs"]["seed"]) if "seed" in s["attrs"] else None,
                  sheet=byname[tgt].get("sheet") if tgt in byname else None,
                  fallback=byname[tgt]["color"] if tgt in byname else 0x400000)
        scripts.append(sc)
    return W, H, els, scripts, bindings


def scene_info(src):
    """Stand-in for what the container knows of the scene (compile_scene `scene`): size from <meta hardware>, and
    from a test-only <meta script programs="a,b" themes="ngay,dem" kind="sign" tracks="id.prop,..."> (the stand-in
    format has one <program>)."""
    p = Dom()
    p.feed(src)
    p.close()
    info = {}
    hw = [m for m in find(p.root, "meta") if "hardware" in m["attrs"]]
    if hw:
        info["size"] = (int(hw[0]["attrs"]["width"]), int(hw[0]["attrs"]["height"]))
    for m in find(p.root, "meta"):
        a = m["attrs"]
        if "script" not in a:
            continue
        lst = lambda k: [x.strip() for x in a.get(k, "").split(",") if x.strip()]  # noqa: E731
        if "programs" in a:
            info["programs"] = lst("programs")
        if "themes" in a:
            info["themes"] = lst("themes")
        if "kind" in a:
            info["kind"] = a["kind"]
        if "tracks" in a:
            info["tracks"] = {tuple(t.split(".", 1)): f"<meta> dòng {m['line']}" for t in lst("tracks")}
    return info


def compile_dom(src, elements=None, base_dir=None, packages=None, loader=None, scene=None):
    """elements: None (stand-in table from read_dom) or {dom id: dict(kind, cap, line[, classes])} from the
    container, in document order. base_dir / packages / loader: where imports are found; scene: programs, themes,
    size, kind, tracks (compile_scene). With elements None, scene defaults to scene_info(src)."""
    W, H, els, scripts, bindings = read_dom(src, strict=elements is None)
    if elements is None:
        scene = dict(scene_info(src), **(scene or {}))
    if elements is None:
        elements = {e["name"]: dict(uid=e["uid"], kind=e["kind"], cap=e["cap"], line=e["line"], classes=e["classes"])
                    for e in els}
    else:
        elements = {k: dict(uid=fnv(k.encode()), kind=v["kind"], cap=v.get("cap", 0), line=v.get("line", 0),
                            classes=list(v.get("classes") or ())) for k, v in elements.items()}
    S, E, sc = compile_scene(elements, scripts, bindings, base_dir, packages, loader, scene)
    return W, H, els, S, E, sc


# ---------------------------------------------------------------------------------------------------- .pdom API
def encode(text, elements=None, base_dir=None, packages=None, loader=None, scene=None):
    """Whole .dom text -> body of the .pdom SCRIPT section (id 3) after owner_uid: u32 len_S, S, u32 len_E, E.
    One call per scene (owner_uid 0): every <script>, `{{ }}` and bind-* of the scene. Raises ScriptError
    (message has the .dom line and the element id). elements: {id: dict(kind, cap, line, classes)} in document
    order. base_dir: directory of the .dom (for import "./x.djs"); packages: extra package directories (as css.py);
    loader: replaces both (fs_loader). scene: dict(programs, themes, size, kind, tracks), see compile_scene."""
    _, _, _, S, E, _ = compile_dom(text, elements, base_dir, packages, loader, scene)
    return struct.pack("<I", len(S)) + S + struct.pack("<I", len(E)) + E


def declarations(text, elements=None, base_dir=None, packages=None, loader=None, scene=None):
    """param / data declarations of a whole .dom (docs/10 §5), for the baker (PARAMS table of .pdom 3). One plain
    dict per declaration, in script then source order:
      kind 'param' | 'data', name, type ('int' 'fix' 'bool' 'color' 'time' 'str(N)', an enum name, or
      'enum(a, b)' when written inline), members (enum member names or None), default (Python value: int, float
      for fix, bool, '#rrggbb', ms for time, member name, str), raw (the int32 slot value, or the UTF-8 bytes of a
      string), range ((lo, hi) as Python values or None), label (str or None), role ('owner' 'manager' 'staff'
      or None), stale (ms or None), script (index of the <script>), slot (('g', global index) or ('s', string
      index) in that script), line, hash (FNV-1a 32 of the name), index (the decl index: E decl record, on the
      board rts_param_set finds it by hash).
    Raises ScriptError like encode()."""
    return compile_dom(text, elements, base_dir, packages, loader, scene)[5].decls


def natives_used(text, elements=None, base_dir=None, packages=None, loader=None, scene=None):
    """Sorted sys/ native numbers the scene's scripts call (docs/11): the baker's REQ section."""
    return compile_dom(text, elements, base_dir, packages, loader, scene)[5].natives


def split(body):
    """encode() bytes -> (S, E); ScriptError if the lengths do not tile the body."""
    if len(body) < 8:
        raise ScriptError("phần SCRIPT quá ngắn")
    ls = struct.unpack_from("<I", body, 0)[0]
    if ls > len(body) - 8:
        raise ScriptError("phần SCRIPT: độ dài S sai")
    le = struct.unpack_from("<I", body, 4 + ls)[0]
    if 8 + ls + le != len(body):
        raise ScriptError("phần SCRIPT: độ dài E sai")
    return body[4:4 + ls], body[8 + ls:]


def decode(body):
    """encode() bytes -> .dom text: one <script ...>...</script> per script (attributes for/budget/seed
    restored), then the bindings as a comment (they belong in the template: `{{ }}` and bind-*)."""
    S, E = split(body)
    D = decode_sections(S, E)
    uid_name = {fnv(n.encode()): n for n in D["elems"]}
    outs, binds = reverse(S, E)
    parts = []
    for s, o in zip(D["scripts"], outs):
        if not o.strip():
            continue  # the hidden script that only holds scene-level bindings
        at = ""
        if s["canvas"]:
            at += f' for="{uid_name.get(s["canvas"], s["canvas"])}"'
        if s["budget"] != DEFAULT_BUDGET:
            at += f' budget="{s["budget"]}"'
        if s["seed"] != 1:
            at += f' seed="{s["seed"]}"'
        parts.append(f"<script{at}>\n{o.rstrip()}\n</script>\n")
    if binds:
        parts.append("<!-- liên kết:\n" + "".join(f"  #{t}.{p} = {e}\n" for t, p, e in binds) + "-->\n")
    return "".join(parts)


def bundle(W, H, els, S, E):
    lines = [f"{W} {H}"]
    for e in els:
        lines.append(f"{e['uid']} {e['kind']} {e['x']} {e['y']} {e['w']} {e['h']} {e['zr']} {e['color']} "
                     f"{e['alpha']} {e['cap']} {int(e['hidden'])} {e.get('sy', 0)}|{e['text']}")
    X = ("\n".join(lines) + "\n").encode()
    return b"LSB1" + struct.pack("<I", len(S)) + S + struct.pack("<I", len(E)) + E + struct.pack("<I", len(X)) + X


def dump(S):
    D = decode_sections(S, struct.pack("<BBHHHHHII", E_MAJOR, 0, E_HDR, 0, 0, 0, 0, 0, 0))
    for si, s in enumerate(D["scripts"]):
        print(f"script {si}: {len(s['nodes'])} nút, {len(s['funcs'])} hàm")
        for i, (k, n, line, first, aux, val) in enumerate(s["nodes"]):
            print(f"  {i:4} {KIND_NAME.get(k, k):8} n={n} kid={first} aux={aux} val={val} dòng {line}")


def main(argv):
    args = [a for a in argv[1:] if not a.startswith("--")]
    try:
        src = open(args[0], encoding="utf-8").read()
        W, H, els, S, E, sc = compile_dom(src, base_dir=os.path.dirname(os.path.abspath(args[0])))
        if "--reverse" in argv:
            cmds = [e["spec"].split(":", 1)[1] for e in sc.events if e["spec"] and e["spec"].startswith("command:")]
            outs, binds = reverse(S, E, kind=sc.info.get("kind"))
            for i, o in enumerate(outs):
                print(f"// ---- script {i}\n{o}")
            for t, p, e in binds:
                print(f"// bind {t}.{p} = {e}")
            return 0
        if "--dump" in argv:
            dump(S)
            return 0
        open(args[1], "wb").write(bundle(W, H, els, S, E))
    except ScriptError as ex:
        print(f"lỗi: {args[0] if args else ''}: {ex}", file=sys.stderr)
        return 1
    except (IndexError, OSError) as ex:
        print(f"{ex}\n{__doc__}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
