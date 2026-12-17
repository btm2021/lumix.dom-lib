#!/usr/bin/env python3
"""dom2pdp.py: compiler v3, .dom (DOM 2) -> .pdp (display program, format of the builder given, V2_SPEC.md).

    python3 -I v2/compiler/dom2pdp.py <scene.dom> -o <out> [--assets DIR] [--bits N] [--embed] [--sheet NAME=file]
                                      [--catalog FILE] [--pdp-tools DIR] [--build DIR] [--opt 0|1|2] [--map]
                                      [--read-rate B/S] [--read-margin MS] [--ram-budget BYTES] [--plan min|fill]
                                      [--lmv 1|2] [--video-codec auto|pd8|bc1] [--video-read-rate B/S]
                                      [--z] [--lmz N] [--inflate-rate B/S] [--formats pick|keep]
        the one compiler of a scene (ADR-0141 section 2): writes <out>.pdp, <out>.json (report), <out>.dpv when the
        scene has a script (the program of the script VM: v2/tools/dpvm.py is the script backend, cells.py the seam;
        --map: also <out>.map) and, when the scene has external assets, <out>.assets/<id>.lma|.lmv
        (the older form "<scene.dom> <out.pdp>" still works: report in <out.pdp>.json). --assets: default the .dom's
        directory. --sheet: the pixels of a canvas sprite sheet (planar R, G, B; default <assets>/<NAME>.bin)
        (ADR-0141: id = 16 hex digits of the SHA-256 of the file). --bits: colour bits of the board (default 6:
        pictures RGB6, video RGB565; 7..8: RGB, RGB888); --embed: every picture inside the .pdp (cards without a drive,
        cloud); else a picture whose payload is >= 4096 B is its own LMA1 file. --pdp-tools: directory of the builder
        pdp.py of the runtime the file is for (default v2/tools); --build: where the v1 font tool is built (default
        v2/compiler/build). Warnings of the front end go to stderr and to the report.

Deterministic and choice-free: every construct maps to one fixed lowering, no cost-based or heuristic choice, same
input -> same bytes (no dict/set/hash order reaches the output, integers only).

  front end   v1's dom/prepare.py as a library: normalize_v2 + layout (CSS, boxes, programs, tracks, text, effects)
  programs    one slide each: dur = program dur + exit, overlap = exit (several programs; the entering slide is drawn
              under the leaving one: DP_SF_UNDER, as v1 draws the exiting program on top); one program without dur:
              one slide of STAY_MS
  tracks      v1 step records (in:/out:, @track, delay, stagger: prepare.py writes them as phase-bound key tracks)
              -> keys exactly as rt_load.c builds them -> timeline pieces on the slide clock (enter/loop from 0, exit
              from the program's dur), cycles unrolled, smoothstep = one ease table equal to rt.c's ease()
  in/out fx   fade: ALPHA x q; slide-*: X/Y offset of the content inside the element's box (the layer box), q = the
              FX_T track; other fx (wipe, curtain, blinds, dissolve): compile error
  rect        static: INDEXED 1x1 tiled (COPY, opaque when alpha 255); moving: COV1 sprite (OVER) of the part of the rect its
              layer box can show over the x / y tracks (whole rect when a script moves it)
  img         6-bit picture (RGB6, planar, one byte per sample; --bits 7..8: RGB), COPY; stored once (content key);
              payload >= 4096 B: external (LMA1 file, DP_AF_EXT stub) unless --embed
  video       BUFFER layer of its own buffer + VIDEO ext entry; the clip <assets>/<src>.lmv baked to the box (lmv.py):
              --lmv 1 (default until the card reports lmv 2) LMV1; --lmv 2 LMV2 (ADR-0145, D68: of PD8 / BC1 the prettier
              one whose stream fits --video-read-rate, default 200000 B/s; the source fps up to 60 when it fits, else
              the 30 fps cap); report "videos"
  stream      BUFFER layer of its own buffer + STREAM ext entry (the card draws rt_canvas into it)
  loops       a layer whose every track repeats (loops, marquee, recipe curves, parents' alpha) with a period shorter
              than its slide: one period + loop_ms (L2)
  parents     an ancestor's alpha track multiplies in like v1's rt_parent (L3); its x/y loops are copied down by prepare
  outside     elements outside every program are drawn in every slide, on the scene clock (L4)
  text        GLYPH layer: the v1 font glyphs (fonts.py) in one shared 1-bit atlas, layout baked at v1's pen
              positions; box = element box cut to v1's text strip; scroll (marquee) = X pieces, wrap times exact.
              @font-face (TTF/OTF) at font-size: fonts.TtfFont (Pillow), 8-bit atlas (ATLAS) of the static texts'
              characters + the live charset (unicode-range), fallback box = code point 0
  {{ field }} prefix as baked text + GLYPH layer on a live text slot (left aligned only)
  script      scripts beyond data declarations: compiled by dpvm on this element tree; what they drive (property
              cells, live texts, canvases) gets value / text slots bound to the layers lowered here (cells.py); the
              .dpv carries the slot tables. Programs are slides as without a script: go(p) = the service moves the
              scene clock to the start of program p (report "programs": start_ms); slide i = program i
  DOM 1       a <screen> file (the games): prepare.layout as it is, one slide
  effects     recipes/ (fixed-block lowerings); a filter's layers replace its text (v1: the filter draws the text)
  plan        CR-14 (V2_SPEC 3.7): the residency plan of the external pictures in the .pdp (pdp.plan_compute: when the
              host reads and frees each one, one reader at --read-rate + --read-margin); over --ram-budget at one time:
              compile error naming the time, the pictures and their elements; --plan min (default: the
              minimal plan, the rest of the budget is left to the next ad) | fill (Belady fills the budget, fewer reads)
  transition  <scene transition="off" | "end MS" | "start MS">: header scene_tr (the firmware draws it, D65)
  --z         ADR-0145 section 2: the .pdp and every .lma written in an LMZ1 container (lmz.py) when that is smaller;
              names, ext table, crc stay those of the file itself, so the .pdp inside is the one without --z except
              its plan, whose wrapped pictures read stored / rate + size / --inflate-rate (pdp.PLAN_INFLATE_RATE) only with
              --lmz 2; a file is wrapped only when Z <= 3/4 F (lmz.pick)
  --lmz N     what the target reports in GET /rt2 "lmz" (ADR-0146): 1 (default) stores the pushed files raw, so the plan
              counts every picture raw even with --z; 2 keeps the wrapped body as received, so the plan uses wrapped sizes
"""
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
V2 = os.path.dirname(HERE)
REPO = os.path.dirname(V2)

PANEL_W, PANEL_H = 192, 64
STAY_MS = 3_600_000  # the slide of a program that never ends (one hour, then the same again)
K_RECT, K_TEXT, K_IMAGE, K_VIDEO, K_GROUP, K_PROGRAM, K_BORDER, K_CANVAS = range(1, 9)
K_DEFF, K_STREAM = 11, 12
RAM_BUDGET = 400 * 1024  # CR-14: external images held or being read at once (--ram-budget)
EXT_MIN = 4096  # ADR-0141 3a: a picture payload at least this long is its own LMA1 file (unless --embed)
FITS = ("none", "cover", "contain", "fill")  # prepare.py FITS (e["fit"] = index)
P_X, P_Y, P_ALPHA, P_FX_T = 0, 1, 7, 15
PROP_NAMES = {0: "x", 1: "y", 2: "w", 3: "h", 4: "z", 5: "src_x", 6: "src_y", 7: "alpha", 8: "color", 15: "fx_t",
              32: "scale"}
PH_LOOP, PH_ENTER, PH_EXIT, PH_ONCE = 0, 1, 2, 3
A_EASE, A_TRACK, A_REL = 1, 8, 64
FX = ("none", "fade", "slide-left", "slide-right", "slide-up", "slide-down", "wipe-left", "wipe-right", "wipe-up",
      "wipe-down", "curtain", "blinds", "dissolve")
OV_CLIP, OV_ELLIPSIS, OV_SCROLL, OV_SHRINK = 0, 1, 2, 3
SCROLL_PPS = 32  # rt.c tbox_tick: scroll_pps 0 -> 32 px/s (prepare.py never sets it)


class CompileError(Exception):
    pass


class Aperiodic(Exception):
    """L2: the element does not repeat with the period tried; need = a period it repeats with (None: it does not)"""

    def __init__(self, need=None):
        Exception.__init__(self, need)
        self.need = need


def lcm(a, b):
    import math
    return a * b // math.gcd(a, b)


def isect(a, b):
    r = (max(a[0], b[0]), max(a[1], b[1]), min(a[2], b[2]), min(a[3], b[3]))
    return r if r[0] < r[2] and r[1] < r[3] else None


def shift(b, dx, dy):
    return (b[0] + dx, b[1] + dy, b[2] + dx, b[3] + dy)


PANEL = (0, 0, PANEL_W, PANEL_H)


def moved(b, ebox, hull, panel=PANEL):
    """box b (absolute, element at rest) over every place the element takes (hull = its box's hull), on the panel"""
    if b is None:
        return None
    return isect((b[0] + hull[0] - ebox[0], b[1] + hull[1] - ebox[1], b[2] + hull[2] - ebox[2],
                  b[3] + hull[3] - ebox[3]), panel)


class Compiler:
    def __init__(self, dom, out, assets=None, catalog=None, pdp_tools=None, build=None, bits=6, embed=False,
                 sheets=None, opt=2, inline=True, report=None, plan=None, lmv=1, video_codec="auto", video_rate=None,
                 z=False, formats="pick", rowops="auto"):
        if not 1 <= bits <= 8:
            raise CompileError("--bits %d: 1..8" % bits)
        self.dom, self.out = dom, out  # out None: nothing is written (pdp_bytes, dpv_bytes, report)
        self.assets_dir = assets or os.path.dirname(os.path.abspath(dom))
        self.report_path = report or (out + ".json" if out else None)
        self.bits, self.embed = bits, embed
        self.plan_opts = plan or {}  # CR-14 residency plan: rate_bps, margin_ms, budget, inflate_rate (pdp.plan_compute)
        self.lmv, self.video_codec, self.video_rate, self.z = lmv, video_codec, video_rate, z  # ADR-0145
        self.formats = formats  # flux 1.6.1 lot E: "keep" = the formats as lowered (A/B draw_us on the card)
        self.rowops = rowops  # 1.7.1 (ADR-0155): header row-op hint, auto (the card picks per op) | swar | pie
        self.sheets, self.opt, self.inline = dict(sheets or {}), opt, inline
        self.vm = self.dpv_bytes = self.vm_map = None
        self.buflist = []  # (format, w, h, palette) of every display buffer, in slot order
        self.bufs = {}  # element uid -> (buffer slot, ext kind, fit, loop, bg, file bytes or None) of a video / stream
        self.catalog_path = catalog or os.path.join(V2, "score", "scenes", "deffs", "catalog.json")
        tools = os.path.abspath(pdp_tools or os.path.join(V2, "tools"))
        sys.path.insert(0, HERE)
        sys.path.insert(0, tools)
        import pdp  # the builder of the target runtime
        if os.path.dirname(os.path.abspath(pdp.__file__)) != tools:
            raise CompileError("pdp.py imported from %s, not %s" % (pdp.__file__, tools))
        import timeline
        import fonts
        import recipes
        import recipes._util  # noqa: F401
        self.P, self.T, self.F, self.R = pdp, timeline, fonts, recipes
        self.build_dir = build or os.path.join(HERE, "build")
        self.report = dict(pdp_tools=tools, bits=bits, embed=embed, warnings=[], effects={}, layers=0, segments=0,
                           slides=0)
        self.acache, self.aphoto, self.aorder = {}, set(), []
        self.fonts = {}

    # ------------------------------------------------------------------ helpers
    def err(self, el, msg):
        raise CompileError("%s: %s" % ("element '%s' (line %s)" % (el["id"], el["line"]) if el else "scene", msg))

    def asset(self, a, photo=False):
        """the one stored copy of an asset with these bytes"""
        if a is None:
            return None
        if type(a) is not self.P.Asset:
            return a  # the builder's own objects (font atlas, text layout): shared by the builder itself
        key = a.encode()
        if key not in self.acache:
            self.acache[key] = a
            self.aorder.append(key)
        if photo:
            self.aphoto.add(key)
        return self.acache[key]

    def font(self, fid, el):
        if fid not in self.fonts:
            try:
                if fid > 2:  # @font-face (prepare.py made it): glyphs of every static text in it + its live charset
                    f = self.sc.ttf[fid]
                    f.bake([e["text"].decode("utf-8") for e in self.sc.els if e["kind"] == K_TEXT and e["font"] == fid] +
                           [b[0] for b in getattr(self, "bind", {}).values()])
                    self.fonts[fid] = f
                else:
                    self.fonts[fid] = self.F.V1Font(self.F.tool(self.build_dir), fid) if fid else self.F.Font5x7()
            except (self.F.FontError, ValueError) as ex:
                self.err(el, str(ex))
        return self.fonts[fid]

    def load_bin(self, name, n, el):
        path = os.path.join(self.assets_dir, name + ".bin")
        if not os.path.exists(path):
            self.err(el, "asset %s missing (%s)" % (name, path))
        b = open(path, "rb").read()
        if len(b) != n:
            self.err(el, "asset %s: %d bytes, expected %d" % (name, len(b), n))
        return b

    def sheet(self, name, n, el):
        """the pixels of a canvas sprite sheet: --sheet NAME=file, else <assets>/<NAME>.bin (planar R, G, B)"""
        b = self.sheets.get(name)
        if b is None:
            path = os.path.join(self.assets_dir, name + ".bin")
            if not os.path.exists(path):
                self.err(el, "sprite() / tiles() need the sheet pixels (--sheet %s=file, or %s)" % (name, path))
            b = open(path, "rb").read()
        if len(b) != n:
            self.err(el, "sheet '%s': %d bytes, expected %d (planar R, G, B)" % (name, len(b), n))
        return b

    def newbuf(self, fmt, w, h, pal=None):
        self.buflist.append((fmt, w, h, pal))
        return len(self.buflist) - 1

    # ------------------------------------------------------------------ front end (v1, unchanged)
    def front(self):
        sys.path.insert(0, os.path.join(REPO, "dom"))
        import prepare as PR
        src = open(self.dom, encoding="utf-8").read()
        import particles as PA  # ADR-0157 section 7: <particles .../> -> an empty <div> placed by the front end
        try:
            src, self.parts = PA.rewrite(src)
        except PA.ParticleError as ex:
            raise CompileError("particles: %s" % ex)
        base = os.path.dirname(os.path.abspath(self.dom))
        dom1 = bool(re.search(r"<screen\b", src)) and not re.search(r"<scene\b", src)
        M = PR.script_module()  # dom/script.py: its checked tree of the scripts is what the backend compiles
        got, orig = {}, M.compile_scene

        def spy(*a, **k):
            got["r"] = orig(*a, **k)
            return got["r"]
        M.compile_scene = spy
        try:
            if dom1:
                info = {}
                sc = PR.layout(src, None, self.report["warnings"], 2, None, base)
            else:
                norm, info = PR.normalize_v2(src, None)
                PR.check_packages(src, None, self.catalog_path)
                info["deff_catalog"] = self.catalog_path
                info["ttf"], info["assets"] = self.F.TtfFont, self.assets_dir  # @font-face (prepare.py ttf_font)
                sc = PR.layout(norm, None, self.report["warnings"], 3, info, base, None)
        except PR.DomError as ex:
            raise CompileError("prepare.py: %s" % ex)
        finally:
            M.compile_scene = orig
        self.scene_tr = self.transition(src)
        self.panel = (0, 0, sc.W, sc.H)  # the scene's panel (prepare.py: 1..4096 each way)
        for e in sc.els:  # the box rule of prepare.py's .pdom writer ("hộp quá lớn"): past it the builder cannot encode
            if not (all(-32768 <= e[k] <= 32767 for k in ("x", "y", "z", "sx", "sy")) and 0 <= e["w"] <= 32767 and
                    0 <= e["h"] <= 32767 and e["x"] + e["w"] <= 32767 and e["y"] + e["h"] <= 32767):
                self.err(e, "box %d,%d %dx%d (z %d, sx %d, sy %d) too large: x, y, w, h, x + w, y + h within int16, as "
                         "in .pdom" % (e["x"], e["y"], e["w"], e["h"], e["z"], e["sx"], e["sy"]))
        scripted = dom1 and "r" in got
        for scr in info.get("scripts") or []:  # only data field declarations: the {{ }} bindings use them, no VM
            body = re.sub(r"//[^\n]*", "", scr["src"])
            if scr.get("canvas") or re.sub(r"\s*data\s+\w+\s*:[^;]*;", "", body).strip():
                scripted = True
        self.script = got["r"] if scripted else None  # (S bytes, E bytes, script scene of dom/script.py)
        if sc.events and not scripted:
            raise CompileError("events have no lowering")
        self.cat = {}
        for e in json.load(open(self.catalog_path))["effects"]:
            self.cat[e["name"] + "@" + e["version"]] = e
        return sc

    def transition(self, src):
        """<scene transition="off" | "end 500" | "start 1000">: the scene transition the firmware draws (header
        scene_tr; default on, at the end, 500 ms); the compiler draws nothing"""
        m = re.search(r"<scene\b[^>]*?\btransition\s*=\s*\"([^\"]*)\"", src)
        if not m:
            return 0
        v = m.group(1).split()
        if v == ["off"]:
            return self.P.scene_tr_pack(False)
        if len(v) in (1, 2) and v[0] in ("end", "start") and (len(v) == 1 or v[1].isdigit()):
            ms = int(v[1]) if len(v) == 2 else 500
            if ms <= self.P.STR_MAX_MS:
                return self.P.scene_tr_pack(True, v[0], ms)
        raise CompileError('scene: transition="%s": "off", "end MS" or "start MS" (MS 0..2000)' % m.group(1))

    # ------------------------------------------------------------------ tracks (rt_load.c track() + rt.c anim_apply)
    def keys_of(self, el, steps, prop):
        keys, prev, per, reps = [], None, 0, 1
        for (p, fl, rp, role, a, b, t0, du, pe) in steps:
            if fl & A_REL:
                rest = {P_X: el["x"], P_Y: el["y"], P_ALPHA: el["alpha"], P_FX_T: 32768}[prop]
                a, b = a + rest, b + rest
            if prop == P_ALPHA:
                a, b = max(0, min(255, a)), max(0, min(255, b))
            if prop == P_FX_T:
                a, b = max(0, min(32768, a)), max(0, min(32768, b))
            t1 = t0 + du
            if keys and t0 < keys[-1][0]:
                self.err(el, "%s steps overlap in time" % PROP_NAMES[prop])
            ease = self.T.SMOOTH if fl & A_EASE else self.T.LIN
            if not keys:
                keys.append((t0, a, self.T.LIN))
                per, reps = pe, rp
            elif a != prev:
                keys += [(t0, prev, self.T.LIN), (t0, a, self.T.LIN)]
            keys.append((t1, b, ease))
            prev = b
        cyc = max(per, keys[-1][0])
        return keys, cyc, (reps if per else 1)

    def lower_keys(self, b, keys, t_base, cyc, reps, t_end):
        if cyc == 0:
            b.set(t_base, keys[-1][1])
            return
        k = 0
        while t_base + k * cyc < t_end and (reps == 0 or k < reps):
            base = t_base + k * cyc
            b.set(base, keys[0][1])
            for ka, kb in zip(keys, keys[1:]):
                if kb[0] > ka[0]:  # rt.c lerp truncates toward 0: a falling key piece rounds up
                    b.ramp(base + ka[0], base + kb[0], ka[1], kb[1], kb[2], ceil=kb[1] < ka[1])
                else:
                    b.set(base + kb[0], kb[1])
            k += 1

    def motion(self, el, slide):
        """slide-clock tracks of an element: X, Y (absolute), A (own alpha), fx: [(kind, q track)] per phase."""
        by = {}
        for st in el["anims"]:
            prop, fl = st[0], st[1]
            ph = (fl >> 4) & 3
            if prop not in (P_X, P_Y, P_ALPHA, P_FX_T):
                self.err(el, "animated property %s has no lowering" % PROP_NAMES.get(prop, prop))
            if fl & 128 or not (fl & A_TRACK or st[8] or prop == P_FX_T):
                self.err(el, "a step outside a track (or a theme token track) has no lowering")
            if ph == PH_ONCE:
                self.err(el, "phase 'once' (first entry only) has no lowering: every slide period plays the same")
            if ph == PH_EXIT and (not slide["exits"] or el["uid"] in self.glob):
                continue  # one program: it re-enters itself; outside every program: it never leaves (prepare warns)
            by.setdefault((prop, ph), []).append(st)
        dur, L = slide["prog_dur"], slide["len"]
        m = dict(fx=[])
        for prop, rest in ((P_X, el["x"]), (P_Y, el["y"]), (P_ALPHA, el["alpha"])):
            b = self.T.Builder(rest)
            phs = [ph for ph in (PH_LOOP, PH_ENTER, PH_EXIT) if (prop, ph) in by]
            if PH_LOOP in phs and PH_ENTER in phs:
                self.err(el, "%s: a loop and an enter track on one property" % PROP_NAMES[prop])
            for ph in phs:
                keys, cyc, reps = self.keys_of(el, by[(prop, ph)], prop)
                self.scene_clock(el, slide, cyc, reps)
                t0 = dur if ph == PH_EXIT else 0
                t_end = dur if (ph != PH_EXIT and (prop, PH_EXIT) in by) else L
                if ph != PH_EXIT and (prop, PH_EXIT) in by and (reps == 0 or reps * cyc > dur):
                    self.err(el, "%s: the enter/loop track runs into the exit phase" % PROP_NAMES[prop])
                self.lower_keys(b, keys, t0, cyc, reps, t_end)
            m[{P_X: "X", P_Y: "Y", P_ALPHA: "A"}[prop]] = self.T.clip(b.track(), L)
        for ph in (PH_LOOP, PH_ENTER, PH_EXIT):
            if (P_FX_T, ph) not in by:
                continue
            steps = by[(P_FX_T, ph)]
            kinds = sorted({st[3] >> 3 for st in steps})
            if len(kinds) != 1:
                self.err(el, "several in/out effects in one phase")
            kind = FX[kinds[0]] if kinds[0] < len(FX) else "?"
            if kind not in ("none", "fade", "slide-left", "slide-right", "slide-up", "slide-down"):
                self.err(el, "in/out effect '%s' has no lowering (fade and slide-* do)" % kind)
            b = self.T.Builder(32768)
            keys, cyc, reps = self.keys_of(el, steps, P_FX_T)
            self.scene_clock(el, slide, cyc, reps)
            self.lower_keys(b, keys, dur if ph == PH_EXIT else 0, cyc, reps, L)
            m["fx"].append((kind, self.T.clip(b.track(), L)))
        moving = m["X"].varies() or m["Y"].varies()
        if moving and any(k.startswith("slide") for k, _ in m["fx"]):
            self.err(el, "x/y track together with a slide in/out effect has no lowering")
        return m

    def scene_clock(self, el, slide, cyc, reps):
        """L4: an element outside every program runs on the scene clock; a slide restarts it, so each of its tracks
        must repeat forever with a period that divides every program's duration (one program that never ends: any)"""
        if el["uid"] not in self.glob or slide["stay"]:
            return
        if reps != 0 or cyc <= 0 or any(s["prog_dur"] % cyc for s in self.slides):
            self.err(el, "outside every program: a track that does not repeat forever with a period dividing every "
                         "program's dur has no lowering (the programs restart it)")

    def ancestors(self, el):
        u, out = el["parent"], []
        while u:
            p = self.byuid.get(u)
            if p is None or p["kind"] == K_PROGRAM:
                break
            out.append(p)
            u = p["parent"]
        return out

    def parents_alpha(self, el, slide):
        """alpha factors of the ancestors, nearest first: an int, or a Track when the ancestor's alpha moves (v1
        rt_parent multiplies them in every frame, rounded per level; its x / y loops prepare copies down to the
        children; its in/out effect is its own); None = a hidden one"""
        fs = []
        for p in self.ancestors(el):
            if p["hidden"]:
                return None
            if any(st[0] == P_ALPHA for st in p["anims"]):
                a = self.motion(p, slide)["A"]
                fs.append(a if a.varies() else a.init)
            else:
                fs.append(p["alpha"])
        return fs

    def anim_period(self, el, slide):
        """L2: least common period of every keyed track of the element and of its ancestors' alpha (0: none), or
        None when one of them does not repeat forever from the slide start"""
        P = 0
        for e in [el] + self.ancestors(el):
            by = {}
            for st in e["anims"]:
                prop, ph = st[0], (st[1] >> 4) & 3
                if e is not el and prop != P_ALPHA:
                    continue
                if ph == PH_EXIT and (not slide["exits"] or e["uid"] in self.glob):
                    continue
                if ph not in (PH_LOOP, PH_ENTER):
                    return None
                by.setdefault((prop, ph), []).append(st)
            for (prop, ph), steps in sorted(by.items()):
                if prop not in (P_X, P_Y, P_ALPHA, P_FX_T):
                    return None  # motion() names the error
                _, cyc, reps = self.keys_of(e, steps, prop)
                if reps != 0 or cyc <= 0:
                    return None
                P = lcm(P or 1, cyc)
        return P

    def scroll_period(self, el):
        """L2: period of a marquee (text-scroll wider than its box), 0 if the element has none"""
        if el["kind"] != K_TEXT or el["id"] in self.bind or (el["style"] >> 8) & 255 != OV_SCROLL or el["style"] & 16:
            return 0
        fnt = self.font(el["font"], el)
        tw = min(fnt.width(fnt.resolve(el["text"].decode("utf-8"))), el["cap"] * self.maxadv(fnt, el))
        if tw <= el["w"]:
            return 0
        span = el["w"] + tw  # so = floor(t * pps / 1000) mod span
        import math
        return span * 1000 // math.gcd(span * 1000, SCROLL_PPS)

    @staticmethod
    def maxadv(fnt, el):
        return max(fnt.font_max_adv, 8 if el["font"] == 2 else 0, 6)

    # ------------------------------------------------------------------ layer params from motion
    def x_fn(self, m, el, base):
        """X param track: base + element x - its static x + slide offsets"""
        x0, aw = el["x"], el["w"]
        kinds = [k for k, _ in m["fx"]]

        def f(x, *qs):
            v = base + x - x0
            for k, q in zip(kinds, qs):
                hw = aw - ((aw * q) >> 15)
                v += hw if k == "slide-left" else -hw if k == "slide-right" else 0
            return v
        # a moving input rounds up in v1: x (falling lerp: as its piece), +hw (slide-left), never -hw
        return self.T.compose([m["X"]] + [q for _, q in m["fx"]], f,
                              lambda i, up: up if i == 0 else kinds[i - 1] == "slide-left")

    def y_fn(self, m, el, base):
        y0, ah = el["y"], el["h"]
        kinds = [k for k, _ in m["fx"]]

        def f(y, *qs):
            v = base + y - y0
            for k, q in zip(kinds, qs):
                hh = ah - ((ah * q) >> 15)
                v += hh if k == "slide-up" else -hh if k == "slide-down" else 0
            return v
        return self.T.compose([m["Y"]] + [q for _, q in m["fx"]], f,
                              lambda i, up: up if i == 0 else kinds[i - 1] == "slide-up")

    def a_fn(self, m, pal, gain):
        kinds = [k for k, _ in m["fx"]]
        ptr = [p for p in pal if not isinstance(p, int)]
        extra = [gain] if gain is not None else []

        def f(a, *rest):
            qs = rest[:len(kinds)]
            pv = iter(rest[len(kinds):len(kinds) + len(ptr)])
            for pa in pal:
                a = (a * (pa if isinstance(pa, int) else next(pv)) + 127) // 255
            for k, q in zip(kinds, qs):
                if k == "fade":
                    a = (a * q) >> 15
            if extra:
                a = (a * rest[-1] + 127) // 255
            return a
        return self.T.compose([m["A"]] + [q for _, q in m["fx"]] + ptr + extra, f)

    def curve(self, c, L, loop):
        """recipe Curve -> Track over [0, L] (or one period when loop)"""
        T = self.T
        if c.kind == "const":
            return T.Track(c.v)
        if c.kind == "linear":
            if loop:
                raise CompileError("internal: linear curve in a loop")
            b = T.Builder(c.v0)
            t = 0
            while t < L:
                t1 = min(L, t + T.SEG_MAX)
                b.ramp(t, t1, c.v0 + c.num * t // c.den, c.v0 + c.num * t1 // c.den, T.LIN)
                t = t1
            return b.track()
        if c.kind == "periodic":
            n, pn, pd = c.n, c.pnum, c.pden
            tend = (pn // pd) if loop else L
            b = T.Builder(c.fn(0))
            k, ta = 0, 0
            while ta < tend:
                tb = min(tend, -(-(k + 1) * pn // (n * pd)))
                b.ramp(ta, tb, c.fn(ta), c.fn(tb), T.LIN)
                k, ta = k + 1, tb
            return b.track()
        raise CompileError("internal: curve kind %s" % c.kind)

    @staticmethod
    def period_of(c):
        if c.kind == "const":
            return 0
        if c.kind == "periodic" and c.pnum % c.pden == 0:
            return c.pnum // c.pden
        return None

    def layer(self, slide, spec, origin, box, m, el, pal, xoff=None, text=None):
        """one layer IR: spec (recipes LSpec or the text layer), content origin (absolute, at rest), box (absolute,
        static), element motion m, parents' alpha pal, xoff: an extra X track (marquee)."""
        T, P = self.T, self.P
        if box is None:
            return
        L = slide["len"]
        curves = dict(spec.curves)
        gain = spec.gain
        static_motion = not (m["X"].varies() or m["Y"].varies() or m["A"].varies() or m["fx"] or
                             (xoff is not None and xoff.varies()) or any(not isinstance(p, int) for p in pal))
        loop = 0
        allc = list(curves.values()) + ([gain] if gain is not None else [])
        pers = [self.period_of(c) for c in allc]
        if "loop" in slide:  # L2: motion built over one period S = the slide's len; the curves must repeat in it
            for c, p in zip(allc, pers):
                if c.kind != "const" and (p is None or slide["loop"] % p):
                    raise Aperiodic(p)
            loop = slide["loop"]
        elif static_motion and allc and all(p is not None for p in pers) and len({p for p in pers if p}) == 1:
            loop = next(p for p in pers if p)
        if slide["stay"] and not loop and any(c.kind != "const" for c in allc):
            self.err(el, "effect curves on a program that never ends need one integer period")
        tracks = {}
        bx = origin[0] - box[0]
        X = self.x_fn(m, el, bx)
        Xm = X  # the element's motion only (v1 draws a filter's canvas at the element's place: its maps move with it)
        if xoff is not None:
            X = T.compose([X, xoff], lambda a, b: a + b)
        tracks[P.P_X] = X
        tracks[P.P_Y] = self.y_fn(m, el, origin[1] - box[1])
        g = self.curve(gain, L, loop) if gain is not None else None
        tracks[P.P_ALPHA] = self.a_fn(m, pal, g)
        for prm, c in sorted(curves.items()):
            tracks[prm] = self.curve(c, L, loop)
        if spec.kind == "text" and Xm.varies():
            # map columns are box-relative in v2: moved with the element like v1's filter canvas
            if spec.refs[1:2] != [None] and len(spec.refs) > 1:
                k1 = tracks.get(P.K1, T.Track(spec.params.get(P.K1, 0)))
                tracks[P.K1] = T.compose([k1, Xm], lambda k, x: k - (x - bx))
            if spec.flags & P.LF_COLOFF:
                k7 = spec.params.get(P.K7, 0)
                k5 = tracks.get(P.K5, T.Track(spec.params.get(P.K5, 0)))
                tracks[P.K5] = T.compose([k5, Xm], lambda k, x: k - (((x - bx) * k7) >> 8))
        params = dict(spec.params)
        for prm, tr in tracks.items():
            tr = T.split_long(T.clip(tr, loop or L))
            if prm in (P.P_X, P.P_Y):  # positions: v1's rounding (alpha: within 1/255 anyway)
                tr = T.v1_rounding(tr)
            params[prm] = tr.init
            tracks[prm] = tr
        if not params.get(P.P_ALPHA, 255) and not tracks[P.P_ALPHA].pieces and not (self.vm and 7 in self.vm.drives(el) + tuple(
                p for _, p in self.vm.groups(el))):
            return  # never visible (alpha 0 that no track and no script changes)
        slide["layers"].append(dict(spec=spec, box=box, params=params, tracks=tracks, loop=loop, text=text,
                                    refs=([self.asset(a, spec.cls == "photo") for a in spec.refs] + [None] * 4)[:4],
                                    mask=self.asset(spec.mask), name=el["id"] + ("." + spec.name if spec.name else "")))

    # ------------------------------------------------------------------ elements
    def element(self, slide, el):
        if el["kind"] in (K_GROUP, K_PROGRAM) or (el["kind"] == K_DEFF and el["param"] & 255 == 3):
            return  # groups are not drawn; a filter is drawn with its text
        if (el["hidden"] and not (self.vm and 13 in self.vm.props(el))) or any(p["hidden"] for p in self.ancestors(el)):
            return  # hidden, and no script shows it
        lower = self.vm.lower if self.vm and self.vm.owns(el) else self.element_in
        gated = slide["exits"] and slide["overlap"] and el["uid"] in self.glob
        pm = None if gated else self.anim_period(el, slide)
        ps = self.scroll_period(el)
        S = lcm(pm or 1, ps or 1) if pm is not None and (pm or ps) else 0
        while 0 < S < slide["len"]:  # L2: one period + loop_ms; anything that does not repeat in S: the whole slide
            keep = (dict(self.acache), list(self.aorder), set(self.aphoto),
                    json.dumps(self.report["effects"]), len(self.report.get("live", [])), dict(self.bufs),
                    len(slide["layers"]), len(self.buflist))
            try:
                return lower(dict(slide, len=S, loop=S, full=slide["len"]), el)
            except Aperiodic as ex:
                (self.acache, self.aorder, self.aphoto, eff, nlive, self.bufs, nl, nb) = keep
                del self.buflist[nb:]
                self.report["effects"] = json.loads(eff)
                del self.report.setdefault("live", [])[nlive:]
                del slide["layers"][nl:]
                S = lcm(S, ex.need) if ex.need else 0
        lower(slide, el)

    def element_in(self, slide, el):
        P, U = self.P, self.R._util
        pal = self.parents_alpha(el, slide)
        m = self.motion(el, slide)
        if el["uid"] in self.glob and slide["exits"] and slide["overlap"]:
            # L4: the next slide draws it from its start (under this one): this one stops at its program's end
            gate = self.T.Track(1, [(slide["prog_dur"], slide["prog_dur"] + 1, 0, 0, self.T.LIN)])
            m["A"] = self.T.compose([m["A"], gate], lambda a, g: a * g)
        ebox = (el["x"], el["y"], el["x"] + el["w"], el["y"] + el["h"])
        # the element's static box, or the hull of every place it takes (x/y tracks)
        xs = m["X"].values()
        ys = m["Y"].values()
        hull = (min(xs) - el["x"] + ebox[0], min(ys) - el["y"] + ebox[1], max(xs) - el["x"] + ebox[2],
                max(ys) - el["y"] + ebox[3])
        kind = el["kind"]
        drv = self.vm.drives(el) if self.vm else ()
        if el["id"] in self.parts:
            return self.particles(slide, el, m, pal, ebox, hull, drv)
        if 0 in drv or 1 in drv:  # a script moves it: anywhere on the panel
            if kind not in (K_RECT, K_IMAGE) or (kind == K_IMAGE and (el["sx"] or el["sy"] or el["asset"][2:] !=
                                                                      (el["w"], el["h"]))):
                self.err(el, "the script drives x / y: only a rect or an uncropped img has a lowering")
            hull = (ebox[0] - 8192, ebox[1] - 8192, ebox[2] + 8192, ebox[3] + 8192)
        if kind == K_RECT:
            moving = m["X"].varies() or m["Y"].varies() or any(k.startswith("slide") for k, _ in m["fx"]) or drv
            if not moving:
                sp = U.LSpec(P.KIND_INDEXED, P.B_COPY, refs=[P.idx8_asset(1, 1, [0]), P.pal_asset([el["color"]])],
                             flags=P.LF_WRAP, params={P.K0: 1}, name="")
                org, box = ebox[:2], moved(ebox, ebox, hull, self.panel)
            else:
                # flux 1.7.3: only the part of the rect its layer box can ever show (the box clips every frame): a COV1
                # of the whole rect made 20000x20000 a 50 MB .pdp. The x / y tracks bound the motion (their pieces stay
                # within their end values: every ease table is in 0..1), +-2 px for rounding. A script moves it anywhere.
                org, box, w, h = ebox[:2], moved(ebox, ebox, hull, self.panel), el["w"], el["h"]
                if box is not None and not drv:
                    dx, dy = self.x_fn(m, el, 0).values(), self.y_fn(m, el, 0).values()
                    c0 = min(w - 1, max(0, box[0] - ebox[0] - max(dx) - 2))
                    r0 = min(h - 1, max(0, box[1] - ebox[1] - max(dy) - 2))
                    w = max(1, min(w, box[2] - ebox[0] - min(dx) + 2) - c0)
                    h = max(1, min(h, box[3] - ebox[1] - min(dy) + 2) - r0)
                    org = (ebox[0] + c0, ebox[1] + r0)
                sp = U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.cov1_asset(w, h, [255] * (w * h))],
                             params={P.K0: el["color"]}, name="")
            self.layer(slide, sp, org, box, m, el, pal)
        elif kind == K_IMAGE:
            name, _, w, h = el["asset"]
            b = self.load_bin(name, w * h * 3, el)
            mk = P.rgb6_asset if self.bits <= 6 else P.rgb_asset  # ADR-0137: 8-bit pictures for boards above 6 bit
            a = mk(w, h, list(b[:w * h]), list(b[w * h:2 * w * h]), list(b[2 * w * h:]))
            org = (el["x"] - el["sx"], el["y"] - el["sy"])
            img = (org[0], org[1], org[0] + w, org[1] + h)
            box = moved(isect(img, ebox), ebox, hull, self.panel)
            sp = U.LSpec(P.KIND_SPRITE, P.B_COPY, refs=[a], cls="photo", name="")
            self.layer(slide, sp, org, box, m, el, pal)
        elif kind in (K_VIDEO, K_STREAM):
            buf = self.live_buffer(el)
            sp = U.LSpec(P.KIND_BUFFER, P.B_COPY, aux0=buf, name="")
            self.layer(slide, sp, ebox[:2], moved(ebox, ebox, hull, self.panel), m, el, pal)
        elif kind == K_TEXT:
            self.text(slide, el, m, pal, ebox, hull)
        elif kind == K_DEFF:
            if el["param"] & 255 == 3:
                return  # a filter: drawn with its text
            self.box_effect(slide, el, m, pal, ebox, hull)
        elif kind in (K_GROUP, K_PROGRAM):
            return
        else:
            self.err(el, "element kind %d has no lowering" % kind)

    def particles(self, slide, el, m, pal, ebox, hull, drv):
        """a <particles> element (ADR-0157 section 7): one PARTICLES layer (+ its sheet). Still: lowered for its box on
        the panel (wrap = that box); moving (tracks, a script's x / y): for the element's size, the box its hull."""
        import particles as PA
        P, U = self.P, self.R._util
        attrs = self.parts[el["id"]][0]
        moving = 0 in drv or 1 in drv or m["X"].varies() or m["Y"].varies()
        if 0 in drv or 1 in drv:
            hull = (ebox[0] - 8192, ebox[1] - 8192, ebox[2] + 8192, ebox[3] + 8192)
        box = moved(ebox, ebox, hull, self.panel)
        if box is None:
            return
        org = ebox[:2] if moving else box[:2]
        w, h = (el["w"], el["h"]) if moving else (box[2] - box[0], box[3] - box[1])
        try:
            lw = PA.lower(attrs, w, h, PA.fnv1a(el["id"]), self.particle_image)
        except PA.ParticleError as ex:
            self.err(el, "particles: %s" % ex)
        sp = U.LSpec(P.KIND_PARTICLES, lw.blend, refs=[P.ptab_asset(lw.parts)] + ([lw.sheet] if lw.sheet else []),
                     flags=lw.flags, frame_ms=lw.rate, name="")
        below = list(slide["layers"])
        self.layer(slide, sp, org, box, m, el, pal)
        if len(slide["layers"]) == len(below):
            return
        c = slide.setdefault("particles", [0, 0])
        c[0], c[1] = c[0] + lw.n, c[1] + lw.area
        if c[0] > P.PART_MAX_SLIDE or c[1] > P.PART_MAX_AREA:
            self.err(el, "particles: %d particles, footprint %d px in this slide: at most %d and %d (ADR-0157 section 4)"
                     % (c[0], c[1], P.PART_MAX_SLIDE, P.PART_MAX_AREA))
        pw, ph = self.panel[2], self.panel[3]
        if 2 * (box[2] - box[0]) * (box[3] - box[1]) > pw * ph and any(
                isect(d["box"], box) and not (d["spec"].kind == P.KIND_INDEXED and d["refs"][0].w == d["refs"][0].h == 1)
                for d in below):
            self.report["warnings"].append(
                "element '%s' (line %s): particles over more than half the panel, above layers that are not a flat "
                "colour: each frame redraws them in the whole box (a smaller box or a slower rate costs less)"
                % (el["id"], el["line"]))

    def particle_image(self, iid):
        """skin url(#id): the pixels (w, h, r, g, b) of the <img id=...> of the scene"""
        e = next((x for x in self.sc.els if x["id"] == iid and x["kind"] == K_IMAGE), None)
        if e is None:
            return None
        name, _, w, h = e["asset"]
        b = self.load_bin(name, w * h * 3, e)
        return w, h, list(b[:w * h]), list(b[w * h:2 * w * h]), list(b[2 * w * h:])

    def live_buffer(self, el):
        """the RGB buffer of a <video> / <stream> (one per element, every slide that draws it) and its ext entry"""
        import lmv as V  # only scenes with a <video> need the baker
        P = self.P
        if el["uid"] in self.bufs:
            return self.bufs[el["uid"]][0]
        w, h = el["w"], el["h"]
        if el["kind"] == K_STREAM:
            fit = el["fit"] or FITS.index("cover")
            ent = (P.EXT_STREAM, fit, False, None)
        else:
            src = el["asset"][0]
            path = os.path.join(self.assets_dir, src + ".lmv")
            if not os.path.exists(path):
                self.err(el, "video %s missing (%s)" % (src, path))
            try:
                data, info = V.bake_video(open(path, "rb").read(), w, h, el["fit"], self.bits, el.get("fps", 0), self.lmv,
                                          self.video_codec, self.video_rate)
            except Exception as ex:  # LmvError, Lmv2Error
                self.err(el, "video %s: %s" % (src, ex))
            info = dict(info, element=el.get("id") or el["uid"], src=src, size=len(data),
                        file=hashlib.sha256(data).hexdigest()[:16] + ".lmv")
            self.report.setdefault("videos", []).append(info)
            if info.get("fits") is False:
                self.report["warnings"].append([el.get("id") or src, "video %s: %s %d B/s over --video-read-rate %d even at "
                                                "%d fps" % (src, info["codec"], info[info["codec"] + "_bps"],
                                                            info["read_rate"], info["fps"]), "warn"])
            fit = el["fit"] or FITS.index("cover")  # baked to the box: the card's fit is the identity
            ent = (P.EXT_VIDEO, fit, bool(el.get("loop", 1)), data)
        buf = self.newbuf(P.A_RGB, w, h)
        self.bufs[el["uid"]] = (buf, w, h, el["color"]) + ent
        return buf

    def recipe(self, el, name):
        base = name.split("@")[0]
        try:
            mod = self.R.find(base)
        except self.R.NoRecipe as ex:
            self.err(el, str(ex))
        e = self.report["effects"].setdefault(base, dict(recipe=self.R.module_name(base), instances=0))
        e["instances"] += 1
        return mod, base

    def box_effect(self, slide, el, m, pal, ebox, hull):
        name = el["asset"][0]
        mod, base = self.recipe(el, name)
        if not hasattr(mod, "build"):
            self.err(el, "effect %s: its recipe has no build()" % name)
        inputs = {}
        for k, (iname, ikind, w, h) in enumerate(el.get("inputs") or []):
            inputs[k] = (ikind, w, h, self.load_bin(iname, w * h * (3 if ikind == 0 else 1), el))
        if el.get("mask"):
            self.err(el, "an effect mask has no lowering")
        ctx = self.R._util.Ctx(base, ebox, el["color"], None if slide["stay"] else slide.get("full", slide["len"]),
                               self.cat.get(name), inputs=inputs)
        for sp in mod.build(ctx):
            lb = sp.box or (0, 0, ctx.w, ctx.h)
            box = moved(isect(shift(lb, ebox[0], ebox[1]), ebox), ebox, hull, self.panel)
            self.layer(slide, sp, (ebox[0] + sp.at[0], ebox[1] + sp.at[1]), box, m, el, pal)

    # ---- text
    def text(self, slide, el, m, pal, ebox, hull):
        P, T, U = self.P, self.T, self.R._util
        fnt = self.font(el["font"], el)
        style = el["style"]
        align, valign, wrap, over = style & 3, (style >> 2) & 3, style & 16, (style >> 8) & 255
        if wrap:
            self.err(el, "wrapped text has no lowering")
        W, H = el["w"], el["h"]
        line_h = fnt.line_h
        ay = (0 if valign == 0 else (H - line_h) // 2 if valign == 1 else H - line_h) if line_h <= H else 0
        ox = 0
        if not el["font"]:  # 5x7: prepare aligns through the read position (sx, sy), style stays 0
            ox, ay = -el["sx"], ay - el["sy"]
        bind = self.bind.get(el["id"])
        filters = [x for x in self.sc.els if x["kind"] == K_DEFF and x["parent"] == el["uid"] and x["param"] & 255 == 3]
        if bind is not None:
            if filters:
                self.err(el, "an effect on live text has no lowering")
            return self.live_text(slide, el, m, pal, ebox, fnt, ay, bind)
        text = el["text"].decode("utf-8")
        idx = fnt.resolve(text)
        tw_full = fnt.width(idx)
        # rt_load.c text_style: font chain {pixel16, pixel8, 5x7} / {pixel8, 5x7}; strip width = cap x widest advance
        cw = el["cap"] * self.maxadv(fnt, el) if over == OV_SCROLL else W
        tw = min(tw_full, cw)
        if over in (OV_ELLIPSIS, OV_SHRINK) and tw_full > W:
            self.err(el, "text-overflow ellipsis/shrink that does not fit has no lowering")
        scroll = over == OV_SCROLL and tw > W
        xoff = None
        if scroll:
            ax = 0
            if "loop" in slide and slide["loop"] % self.scroll_period(el):
                raise Aperiodic(self.scroll_period(el))
            xoff = self.marquee(W, tw, slide)
            strip = (ebox[0], ebox[1] + ay + fnt.r0, ebox[2], ebox[1] + ay + fnt.r1)
        else:
            ax = ox + ((W - tw) // 2 if align == 1 else (W - tw) if align == 2 else 0)
            strip = (ebox[0] + ax, ebox[1] + ay + fnt.r0, ebox[0] + ax + tw, ebox[1] + ay + fnt.r1)
        if scroll:
            strip = ebox[0], strip[1], ebox[2], strip[3]
        # v1 clips to the strip it draws (text_build: [0, tw) x line), which moves with a slide in/out effect, and
        # to the element box (the effect's clip); x/y tracks: the hull of every place
        sl = [k for k, _ in m["fx"] if k.startswith("slide")]
        ext = (strip[0] - el["w"] * ("slide-right" in sl), strip[1] - el["h"] * ("slide-down" in sl),
               strip[2] + el["w"] * ("slide-left" in sl), strip[3] + el["h"] * ("slide-up" in sl))
        # pixel8's line is 13 rows and its last one holds only the dot below (ộ ẹ ị ụ ợ ự ỵ): a box one row short of the
        # line (h-12, the usual row) cut it off in v1. A box that cuts only rows under the baseline keeps the rows its
        # glyphs ink there (a box cutting the letters themselves still cuts, like v1).
        cut = ebox
        if ebox[3] < strip[1] - fnt.r0 + fnt.r1 and ebox[3] >= strip[1] - fnt.r0 + fnt.base and tw > 0:
            cv = fnt.coverage(idx, 0, tw)
            ink = max([i // tw for i, v in enumerate(cv) if v] or [-1]) + 1
            cut = (ebox[0], ebox[1], ebox[2], max(ebox[3], min(self.panel[3], strip[1] + ink)))
        clipbox = moved(isect(ext, cut), ebox, hull, self.panel)
        sx, sy = ax, ay + fnt.r0  # strip pixel (0, r0) in the element's coordinates
        pfont = fnt.pdp_font(P)
        chars = fnt.chars(idx)

        def cov():
            return fnt.coverage(idx, 0, tw)
        tl = dict(font=pfont, chars=chars, color=el["color"], L=fnt.L)
        if not filters:
            tf = U.TextFx(el["color"], sx, sy, tw, fnt.r1 - fnt.r0, cov)
            tf.ox, tf.oy = (clipbox[0] - ebox[0], clipbox[1] - ebox[1]) if clipbox else (0, 0)
            self.text_layers(slide, el, m, pal, ebox, hull, tf, tl, clipbox, xoff)
            return
        for f in filters:  # v1: the text is not drawn; every filter draws its source, in order
            if f["anims"]:
                self.err(f, "an animated filter effect has no lowering")
            name = f["asset"][0]
            mod, base = self.recipe(f, name)
            if not hasattr(mod, "filter"):
                self.err(f, "effect %s used as a filter: its recipe has no filter()" % name)
            ibox = (f["x"], f["y"], f["x"] + f["w"], f["y"] + f["h"])
            if ibox != ebox:
                self.err(f, "a filter box different from its text's box has no lowering")
            tf = U.TextFx(el["color"], sx, sy, tw, fnt.r1 - fnt.r0, cov)
            tf.ox, tf.oy = (clipbox[0] - ebox[0], clipbox[1] - ebox[1]) if clipbox else (0, 0)
            ctx = U.Ctx(base, ibox, f["color"], None if slide["stay"] else slide.get("full", slide["len"]),
                        self.cat.get(name))
            mod.filter(tf, ctx)
            self.text_layers(slide, el, m, pal, ebox, hull, tf, tl, clipbox, xoff)

    def text_layers(self, slide, el, m, pal, ebox, hull, tf, tl, clipbox, xoff):
        P, U = self.P, self.R._util
        out = list(tf.below)
        if tf.replace is not None:
            out += tf.replace
        else:
            main = U.LSpec("text", tf.blend, refs=[None, tf.cmap, None, tf.wave], flags=tf.flags, params=tf.params,
                           curves=tf.curves, gain=tf.gain, name="")
            out.append(main)
        out += tf.above
        for sp in out:
            if sp.kind == "text":
                prm = dict(sp.params)
                prm.setdefault(P.K0, tl["color"])
                sp.params = prm
                org = (ebox[0] + tf.sx - tl["L"], ebox[1] + tf.sy)
                self.layer(slide, sp, org, clipbox, m, el, pal, xoff, text=tl)
            else:
                lb = sp.box or (0, 0, ebox[2] - ebox[0], ebox[3] - ebox[1])
                box = moved(isect(shift(lb, ebox[0], ebox[1]), ebox), ebox, hull, self.panel)
                self.layer(slide, sp, (ebox[0] + sp.at[0], ebox[1] + sp.at[1]), box, m, el, pal, xoff)

    def params(self):
        """edit= of the scene (PARAMS rows of .pdom 3: docs/10 section 5) as the report lists them. A .pdp slot has no
        default value, so the card cannot change these yet: one warning each, never dropped silently."""
        out, by_id = [], {e["id"]: e for e in self.sc.els}
        for eid, items in sorted((self.sc.info or {}).get("edit", {}).items()):
            e = by_id.get(eid)
            for item, line in items:
                dv = {"text": lambda: e["text"].decode("utf-8"), "color": lambda: "#%06X" % (e["color"] & 0xFFFFFF),
                      "hidden": lambda: bool(e["hidden"]), "src": lambda: e["asset"][0]}.get(item, lambda: None)()
                out.append(dict(name="%s.%s" % (eid, item), element=eid, item=item, default=dv, line=line, slot=None))
                self.report["warnings"].append([eid, "dòng %s: edit %s ghi vào báo cáo (params), card chưa sửa được: "
                                                "khe .pdp không có giá trị mặc định (chờ backend script)" % (line, item),
                                                "warn"])
        return out

    def marquee(self, W, tw, slide):
        """rt.c tbox_tick: ax = W - so, so = floor(t * 32 / 1000) mod (W + tw), t on the scene clock (the slide's
        start in the first period). One linear piece per pass, from each wrap time (exact) to the next."""
        T = self.T
        span, pps, t0, L = W + tw, SCROLL_PPS, slide["start"], slide["len"]
        b = T.Builder(W - ((t0 * pps // 1000) % span))
        k = t0 * pps // (1000 * span)  # passes before the slide starts
        ta = 0
        while ta < L:
            wrap = -(-(k + 1) * span * 1000 // pps)  # scene time of the next wrap
            tb = min(L, wrap - t0)
            so_a = (ta + t0) * pps // 1000 - k * span
            so_b = (tb + t0) * pps // 1000 - k * span
            b.ramp(ta, tb, W - so_a, W - so_b, T.LIN, ceil=True)  # W - floor(..): rounds up
            ta, k = tb, k + 1
        return b.track()

    def live_text(self, slide, el, m, pal, ebox, fnt, ay, bind):
        P, U = self.P, self.R._util
        prefix, slot, field = bind
        if el["style"] & 3 or (el["style"] >> 8) & 255 not in (OV_CLIP,):
            self.err(el, "live text must be left aligned, overflow clip")
        if m["X"].varies() or m["Y"].varies() or m["fx"]:
            self.err(el, "moving live text has no lowering")
        idx = fnt.resolve(prefix)
        pw = fnt.width(idx)
        pfont = fnt.pdp_font(P)
        y0, y1 = ebox[1] + ay + fnt.r0, ebox[1] + ay + fnt.r1
        tl = dict(font=pfont, chars=fnt.chars(idx), color=el["color"], L=fnt.L)
        if idx:
            box = isect((ebox[0], y0, ebox[0] + min(pw, el["w"]), y1), isect(ebox, self.panel) or (0, 0, 0, 0))
            sp = U.LSpec("text", P.B_OVER, params={P.K0: el["color"]}, name="prefix")
            self.layer(slide, sp, (ebox[0] - fnt.L, y0), box, m, el, pal, text=tl)
        box = isect((ebox[0] + pw, y0, ebox[2], y1), isect(ebox, self.panel) or (0, 0, 0, 0))
        sp = U.LSpec("text", P.B_OVER, params={P.K0: el["color"]}, name="live")
        self.layer(slide, sp, (ebox[0] + pw - fnt.L, y0), box, m, el, pal, text=dict(tl, slot=slot))
        self.report.setdefault("live", []).append(dict(element=el["id"], field=field, slot=slot, prefix=prefix))

    # ------------------------------------------------------------------ main
    def run(self, script_only=False):
        P, T = self.P, self.T
        sc = self.front()
        self.sc = sc
        self.byuid = {e["uid"]: e for e in sc.els}
        if self.script:  # the script backend, on this element tree
            import cells
            self.vm = cells.Backend(self, self.script, self.sheets, self.opt, self.inline)
            if script_only:
                return None
        progs = sc.progs
        stay = len(progs) == 1 and progs[0]["dur"] == 0
        multi = len(progs) > 1
        for p in progs:
            if p["when"] or p["repeat"] > 1 or (multi and (p["dur"] <= 0 or p["next"] != 0)):
                raise CompileError("program '%s': when / repeat / explicit next / no dur in a sequence have no lowering"
                                   % p["pid"])
        slides, start = [], 0
        for p in progs:
            ex = p["exit"] if multi else 0
            dur = STAY_MS if stay else p["dur"]
            slides.append(dict(prog=p, prog_dur=dur, len=dur + ex, overlap=ex, exits=multi, stay=stay, start=start,
                               layers=[], name=p["pid"]))
            start += dur
        self.slides = slides
        for i, s in enumerate(slides):
            nx = slides[(i + 1) % len(slides)]
            if len(slides) > 1 and s["overlap"] > nx["len"] - nx["overlap"]:
                raise CompileError("program '%s': exit %d ms longer than the next program" % (s["name"], s["overlap"]))
        # live text
        self.bind, fields = {}, []
        for b in () if self.vm else sc.bindings or []:  # with a script, {{ }} and bind-* are the VM's (cells.py)
            mm = re.fullmatch(r"(.*?)\{\{\s*([A-Za-z_]\w*)\s*\}\}", b["src"], re.S)
            if b["prop"] != "text" or not mm:
                raise CompileError("binding %s=%r: only 'prefix {{ field }}' text bindings have a lowering"
                                   % (b["target"], b["src"]))
            if mm.group(2) not in fields:
                fields.append(mm.group(2))
            self.bind[b["target"]] = (mm.group(1), fields.index(mm.group(2)), mm.group(2))
        cap = 0
        for d in sc.decls or []:
            if d["name"] in fields:
                mt = re.fullmatch(r"str\((\d+)\)", d.get("type") or "")
                if not mt:
                    raise CompileError("field %s: type %s has no lowering (str(n) does)" % (d["name"], d.get("type")))
                cap = max(cap, int(mt.group(1)))
        # elements of each program
        prog_of = {}
        for e in sc.els:
            u, d = e["parent"], 0
            while u and self.byuid.get(u, {}).get("kind") != K_PROGRAM and d < 64:
                u, d = self.byuid[u]["parent"], d + 1
            prog_of[e["uid"]] = u
        # L4: elements outside every program (prepare's pseudo-programs) are drawn in every slide
        self.glob = {e["uid"] for e in sc.els if e["kind"] != K_PROGRAM and not prog_of[e["uid"]]}
        for si, s in enumerate(slides):
            members = [e for e in sc.els if e["kind"] != K_PROGRAM and
                       (prog_of[e["uid"]] == s["prog"]["uid"] or e["uid"] in self.glob)]
            members.sort(key=lambda e: (e["z"], sc.els.index(e)))
            for e in members:
                self.element(s, e)
        # ---- emit
        pd = P.Pdp(self.panel[2], self.panel[3], bg=0)
        pd.scene_tr = self.scene_tr
        if self.rowops not in P.ROWOPS_HINTS:
            raise CompileError("--rowops %s: auto | swar | pie" % self.rowops)
        pd.rowops = P.ROWOPS_HINTS[self.rowops]
        if fields:
            pd.text_slots(len(fields), max(cap, 1), names=fields)
        if self.vm:
            self.vm.finish()
            import cells
            names = [""] * min(self.vm.nv, 256)  # e.restart() of a <particles>: its K0 slot is named <id>.k0
            for (u, prop), s in self.vm.vslot.items():
                if prop == cells.K0 and s < 256:
                    names[s] = self.byuid[u]["id"] + ".k0"
            pd.value_slots(self.vm.nv, names=names if any(names) else ())
            if self.vm.nt:
                pd.text_slots(self.vm.nt, self.vm.tbytes)
            P.TILE_CHECK = cells.tile_check(P)
        if len(self.buflist) > 8:
            raise CompileError("%d buffers needed (canvas drawing, tile maps, video, stream), the display processor "
                               "has 8" % len(self.buflist))
        lives = sorted(self.bufs.values())
        for i, b in enumerate(self.buflist):
            assert pd.buffer(*b) == i
        for buf, w, h, bg, kind, fit, loop, data in lives:
            ident = hashlib.sha256(data).digest()[:8] if data else bytes(8)
            pd.live_source(kind, buf, fit=fit - 1, loop=loop, bg=bg & 0xFFFFFF, size=len(data) if data else 0,
                           ident=ident)
        used = {q[4] for s in slides for d in s["layers"] for tr in d["tracks"].values() for q in tr.pieces}
        ease_id = {T.LIN: P.EASE_LINEAR, T.STEP: P.EASE_STEP}
        for e in (T.SMOOTH, T.SMOOTH_DOWN, T.SMOOTH_UP, T.LIN_DOWN, T.LIN_UP):  # fixed order, only those used
            if e in used:
                ease_id[e] = pd.ease(T.TABLES[e])
        nseg = nlay = 0
        for s in slides:
            sl = pd.slide(s["len"], s["overlap"], P.SF_UNDER if multi else 0)
            for d in s["layers"]:
                sp, tl = d["spec"], d["text"]
                kw = dict(box=tuple(d["box"]), blend=sp.blend, flags=sp.flags, params=d["params"], loop_ms=d["loop"])
                if sp.mask is not None:
                    kw.update(mask=d["mask"], mask_xy=sp.mask_xy)
                if sp.kind == "text":
                    L = P.text_layer(sl, tl["font"], tl["chars"], kw.pop("box"), "left", d["params"][P.K0],
                                     slot=tl.get("slot"), cmap=d["refs"][1], wave=d["refs"][3], **kw)
                else:
                    L = sl.layer(sp.kind, refs=d["refs"], aux0=sp.aux0, extra_bytes=sp.extra_bytes,
                                 frame_ms=sp.frame_ms, **kw)
                for prm in sorted(d["tracks"]):
                    for (t0, t1, v0, v1, e) in d["tracks"][prm].pieces:
                        L.anim(prm, t0, t1, v0, v1, ease=ease_id[e])
                        nseg += 1
                for b in d.get("binds", ()):  # (param, value slot, mul, add): a script drives it
                    L.bind(*b)
                nlay += 1
        import lmz  # ADR-0145 LMZ1 container (--z); stdlib only
        if not self.embed:
            pd.externalize(EXT_MIN, self.bits)
            pd.residency(**dict(dict(budget=RAM_BUDGET), **self.plan_opts, z=lmz.pick if self.z else None))
        if self.formats == "pick":
            pd.pick_formats()
        try:
            data = pd.build()
        except P.PlanError as ex:
            names = {}
            for s in slides:
                for d in s["layers"]:
                    for a in d["refs"][:1]:
                        if type(a) is P.Asset and a.fmt in P.IMG_FMTS and not a.pre and len(a.encode()) >= EXT_MIN:
                            names.setdefault(P.ExtImage(a, self.bits).name, []).append(d["name"])
            msg = re.sub(r"\b([0-9a-f]{16})\b", lambda m: "%s (%s)" % (m.group(1), ", ".join(
                "'%s'" % x for x in sorted(set(names.get(m.group(1), ["?"]))))), str(ex))
            raise CompileError("residency plan: %s; pictures this big at one time belong in a <video>" % msg)
        errs = P.check(data)
        if errs:
            raise CompileError("pdp check failed: %s" % errs[:5])
        files = {n + ".lma": b for n, b in sorted(pd.ext_files.items())}
        for f, b in files.items():
            errs = P.check_lma(b)
            if errs:
                raise CompileError("%s: %s" % (f, errs[:5]))
        for buf, w, h, bg, kind, fit, loop, vd in lives:
            if vd:
                files[hashlib.sha256(vd).hexdigest()[:16] + ".lmv"] = vd
        self.pdp_bytes = data
        pl = pd.plan if not self.embed else None
        self.report["transition"] = dict(zip(("on", "anchor", "ms"), P.scene_tr_read(P.parse_header(data))))
        self.report["rowops"] = self.rowops
        self.report["plan"] = pl and dict(rows=len(pl["rows"]), reads=pl["reads"], peak_bytes=pl["peak"],
                                          peak_at_ms=pl["peak_at"], pinned=sum(1 for r in pl["rows"] if r[4]),
                                          rate_bps=pl["rate"], budget=self.plan_opts.get("budget", RAM_BUDGET), z=self.z,
                                          mode="fill" if self.plan_opts.get("fill") else "min")
        vm_rep = None
        if self.vm:
            cx = self.vm.cx
            self.dpv_bytes, ram = self.vm.dpv(data)
            vm_rep = dict(cx.stat, code_words=len(cx.words), code_bytes=4 * len(cx.words), dpv_bytes=len(self.dpv_bytes),
                          dpv_sha256=hashlib.sha256(self.dpv_bytes).hexdigest(), vm_ram_bytes=ram, functions=len(cx.funcs),
                          reg_words=cx.dims["reg_words"], call_depth=cx.dims["call_depth"], cells=len(cx.cells),
                          value_slots=self.vm.nv, text_slots=self.vm.nt, opt=self.opt, inline=bool(cx.inline))
            self.report["warnings"] += [["script", w, "warn"] for w in cx.warn]
        base = os.path.splitext(self.out)[0] if self.out else None
        stored = {f: lmz.pick(b) if self.z and f.endswith(".lma") else b for f, b in files.items()}
        if self.out:
            open(self.out, "wb").write(lmz.pick(data) if self.z else data)
            if self.dpv_bytes:
                open(base + ".dpv", "wb").write(self.dpv_bytes)
            elif os.path.exists(base + ".dpv"):
                os.remove(base + ".dpv")  # of an older compile: it would not match this .pdp
        adir = (base or "out") + ".assets"
        if files and self.out:
            os.makedirs(adir, exist_ok=True)
            for f, b in stored.items():
                p = os.path.join(adir, f)
                if not (os.path.exists(p) and os.path.getsize(p) == len(b)):  # named by content: never rewritten
                    open(p + ".part", "wb").write(b)
                    os.replace(p + ".part", p)
        inside = {id(a) for s in pd.slides for L in s.layers for a in L.refs if a is not None}
        inside |= {id(a) for a in pd.globals}
        photo = sum(len(self.acache[k].encode()) for k in self.aorder  # in the .pdp, in its format there
                    if k in self.aphoto and id(self.acache[k]) in inside)
        H = P.parse_header(data)
        self.report.update(file=os.path.basename(self.out or "out.pdp"), file_size=len(data),
                           sha256=hashlib.sha256(data).hexdigest(), vm=vm_rep,
                           programs=[dict(id=s["name"], slide=i, start_ms=s["start"], dur_ms=s["prog_dur"])
                                     for i, s in enumerate(slides)],
                           photo_asset_bytes=photo, scene_bytes=len(data) - photo, ram_bytes=H["ram_bytes"],
                           fixed_bytes=H["fixed_bytes"], arena_bytes=H["arena_bytes"], period_ms=H["period_ms"],
                           slides=len(slides), layers=nlay, segments=nseg, ease_tables=H["n_ease"],
                           slots={f: i for i, f in enumerate(fields)}, text_bytes=H["text_bytes"],
                           fonts={self.F.FONT_NAMES.get(k) or v.name: len(v.g) for k, v in sorted(self.fonts.items())},
                           assets_dir=os.path.basename(adir) if files else None,
                           ext=[dict(file=f, size=len(b)) for f, b in files.items()],
                           ext_bytes=sum(len(b) for b in files.values()), params=self.params(),
                           z=dict(lmz=self.plan_opts.get("lmz", 1), file_stored=len(lmz.pick(data)), ext_stored_bytes=sum(len(b) for b in stored.values()),
                                  wrapped=sum(1 for f in files if stored[f] is not files[f]),
                                  inflate_rate=self.plan_opts.get("inflate_rate", self.P.PLAN_INFLATE_RATE)) if self.z else None,
                           layer_list=[[si, d["name"], d["spec"].kind if isinstance(d["spec"].kind, str)
                                        else P.KIND_NAMES[d["spec"].kind], list(d["box"]), d["loop"],
                                        sum(len(t.pieces) for t in d["tracks"].values())]
                                       for si, s in enumerate(slides) for d in s["layers"]])
        if self.report_path:
            json.dump(self.report, open(self.report_path, "w"), indent=1, ensure_ascii=False)
        return self.report

    def script_map(self):
        """globals, arrays, functions and the listing of the script program (--map)"""
        cx, O = self.vm.cx, self.vm.D.O
        names = ["s%d.%s" % (sx.idx, u.name) for sx, u in cx.vm_units]
        mp = ["# globals"] + ["g%d s%d %s" % (sx.gbase + i, sx.idx, g["name"]) for sx in cx.S
                              for i, g in enumerate(sx.scr.globals)]
        mp += ["# arrays"] + ["a%d s%d %s[%d] %s" % (sx.abase + i, sx.idx, a["name"], a["n"], a["ty"]) for sx in cx.S
                             for i, a in enumerate(sx.scr.arrays)]
        mp += ["# functions"] + ["f%d %s frame %d args %d @%d" % (i, n, f.frame, f.maxargs, o)
                                for i, (n, f, o) in enumerate(zip(names, cx.funcs, cx.offs))]
        return "\n".join(mp + ["# code", O.dis(cx.words, cx.offs, names)]) + "\n"


def main(argv):
    import argparse
    ap = argparse.ArgumentParser(description="compiler v3: .dom -> .pdp")
    ap.add_argument("dom")
    ap.add_argument("out", nargs="?", help="<out.pdp> (older form; report in <out.pdp>.json)")
    ap.add_argument("-o", dest="base", help="output base: <base>.pdp, .json, .dpv (script), .assets/")
    ap.add_argument("--assets", help="directory of the pictures / clips / sheets (default: the .dom's)")
    ap.add_argument("--sheet", action="append", default=[], metavar="NAME=file", help="pixels of a canvas sheet")
    ap.add_argument("--opt", type=int, default=2, choices=(0, 1, 2), help="script optimiser level (default 2)")
    ap.add_argument("--no-inline", action="store_true")
    ap.add_argument("--map", action="store_true", help="with -o: <base>.map (listing of the script program)")
    ap.add_argument("--bits", type=int, default=6, help="colour bits of the board (default 6)")
    ap.add_argument("--embed", action="store_true", help="every picture inside the .pdp (no external asset files)")
    ap.add_argument("--catalog")
    ap.add_argument("--pdp-tools", help="directory of the builder pdp.py of the target runtime (default v2/tools)")
    ap.add_argument("--build", help="build directory of the v1 font tool (default v2/compiler/build)")
    ap.add_argument("--read-rate", type=int, default=213_000, metavar="B/S",
                    help="card read rate the residency plan assumes (default 213000 B/s, pdp.PLAN_RATE)")
    ap.add_argument("--read-margin", type=int, default=100, metavar="MS", help="added to every read (default 100 ms)")
    ap.add_argument("--ram-budget", type=int, default=RAM_BUDGET, metavar="BYTES",
                    help="external images held or being read at once (default 400 KiB)")
    ap.add_argument("--plan", choices=("min", "fill"), default="min",
                    help="residency plan: min (default, room left for the next ad) or fill (fewer reads within the budget)")
    ap.add_argument("--lmv", type=int, choices=(1, 2), default=1,
                    help="video file format: 1 LMV1 (default until the card reports lmv 2), 2 LMV2 (ADR-0145)")
    ap.add_argument("--video-codec", choices=("auto", "pd8", "bc1"), default="auto", help="LMV2 codec (default auto, D68)")
    ap.add_argument("--video-read-rate", type=int, default=200_000, metavar="B/S",
                    help="card read rate an LMV2 stream must fit at the clip fps (default 200000 B/s)")
    ap.add_argument("--formats", choices=("pick", "keep"), default="pick",
                    help="pick: cheaper picture formats, same pixels (Pdp.pick_formats, default); keep: as lowered")
    ap.add_argument("--z", action="store_true", help="write the .pdp and the .lma files LMZ1-wrapped when smaller (ADR-0145)")
    ap.add_argument("--lmz", type=int, choices=(1, 2), default=1,
                    help="the target's GET /rt2 \"lmz\": 2 keeps wrapped files as pushed, so --z plans wrapped reads (default 1: raw)")
    ap.add_argument("--rowops", choices=("auto", "swar", "pie"), default="auto",
                    help="row-op table hint in the header (ADR-0155): auto (default) = the card picks per op, "
                         "swar / pie = that table for this scene")
    ap.add_argument("--inflate-rate", type=int, default=None, metavar="B/S",
                    help="card inflate rate the plan assumes for wrapped pictures (default pdp.PLAN_INFLATE_RATE, an estimate)")
    a = ap.parse_args(argv[1:])
    if bool(a.out) == bool(a.base):
        ap.error("give -o <out> (or the older <out.pdp> argument)")
    out = a.base + ".pdp" if a.base else a.out
    try:
        sheets = {}
        for s in a.sheet:
            name, f = s.split("=", 1)
            sheets[name] = open(f, "rb").read()
        c = Compiler(a.dom, out, a.assets, a.catalog, a.pdp_tools, a.build, a.bits, a.embed, sheets, a.opt,
                     not a.no_inline, a.base + ".json" if a.base else None,
                     dict(rate_bps=a.read_rate, margin_ms=a.read_margin, budget=a.ram_budget, fill=a.plan == "fill",
                          lmz=a.lmz, **({"inflate_rate": a.inflate_rate} if a.inflate_rate else {})),
                     lmv=a.lmv, video_codec=a.video_codec, video_rate=a.video_read_rate, z=a.z, formats=a.formats,
                     rowops=a.rowops)
        rep = c.run()
        if a.map and c.vm:
            open(os.path.splitext(out)[0] + ".map", "w").write(c.script_map())
    except (CompileError, OSError, ValueError) as ex:
        print("dom2pdp: %s: %s" % (a.dom, ex), file=sys.stderr)
        return 1
    for w in rep["warnings"]:
        if len(w) == 2 or w[2] == "warn":
            print("dom2pdp: warning: %s: %s" % (w[0], w[1]), file=sys.stderr)
    if rep["vm"]:
        print("%s.dpv: %d B, VM ram %d, %d cells, %d value + %d text slots" % (
            os.path.splitext(out)[0], rep["vm"]["dpv_bytes"], rep["vm"]["vm_ram_bytes"], rep["vm"]["cells"],
            rep["vm"]["value_slots"], rep["vm"]["text_slots"]))
    print("%s: %d B (scene %d + picture assets %d), ram %d, %d slides, %d layers, %d segments, %s, sha256 %s" % (
        out, rep["file_size"], rep["scene_bytes"], rep["photo_asset_bytes"], rep["ram_bytes"], rep["slides"],
        rep["layers"], rep["segments"], "%d external files %d B in %s" % (len(rep["ext"]), rep["ext_bytes"],
                                                                        rep["assets_dir"]) if rep["ext"] else "no external file",
        rep["sha256"][:16]))
    for v in rep.get("videos") or []:
        print("video %s: LMV%d %s %d B, %d fps%s" % (v["src"], v["lmv"], v.get("codec", ""), v["size"], v["fps"], "" if v["lmv"] == 1 else
              ", PD8 %s dB %s B/s, BC1 %s dB %s B/s, read rate %d" % (v.get("pd8_psnr"), v.get("pd8_bps"), v.get("bc1_psnr"),
                                                                      v.get("bc1_bps"), v["read_rate"])))
    if rep.get("z"):
        print("LMZ1: .pdp %d B stored, ext %d B stored (%d wrapped)" % (rep["z"]["file_stored"], rep["z"]["ext_stored_bytes"],
                                                                       rep["z"]["wrapped"]))
    if rep.get("plan"):
        pl = rep["plan"]
        print("residency plan (%s): %d rows, %d reads a period, peak %d B of %d (at %d ms), %d pinned, %d B/s" % (
            pl["mode"], pl["rows"], pl["reads"], pl["peak_bytes"], pl["budget"], pl["peak_at_ms"], pl["pinned"], pl["rate_bps"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
