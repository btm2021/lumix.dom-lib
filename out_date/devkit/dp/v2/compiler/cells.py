"""cells.py: the seam between the scene compiler (dom2pdp.py) and its script backend (v2/tools/dpvm.py), ADR-0141
section 2. dpvm compiles the scripts of the scene on dom2pdp's own element tree and names what they drive: property
cells (element, property), live texts, canvases. Here each of those gets its layer inputs:

  cell      a value slot bound to the param of every layer the element lowers to (dom2pdp's usual lowering: CSS,
            fonts, pictures, in: / out:, tracks stay): rect / img / particles / text x, y; text src_x, src_y; alpha, color, visible; particles k0 (e.restart()).
            alpha / visible of a group: the same slot on every layer of its children.
            A bound param is the script's alone: an animation on the same layer value is a compile error.
  text      a text a script writes ({{ }}, e.text = ...) or scrolls: one GLYPH layer on a text slot, any font
  canvas    background rect, then (V2_VM.md, "immediate -> retained"): one TILEMAP per tiles() call site (the map is
            the script's byte array, living in a display buffer), one indexed BUFFER (clear / fill / pixel; index 0
            transparent), a pool of one-cell TILEMAP layers (sprite(): x, y, tile from value slots), a pool of GLYPH
            layers on the built-in 5x7 font (text(): x, y, colour, text slot)

plan (what dpvm.write_dpv puts in the VM tables): slot of every cell, text and canvas. Slots and buffers belong to the
scene, so an element drawn in several slides (outside every program) binds the same ones in each."""
import os
import struct

TILE_ONE = 0xFFFF
SHEET_KEY = 0xFF00FF  # rt_script.c SHEET_KEY: this colour of a sprite sheet is transparent in sprite()
K_RECT, K_TEXT, K_IMAGE, K_VIDEO, K_GROUP, K_PROGRAM, K_BORDER, K_CANVAS = range(1, 9)
X, Y, SRC_X, SRC_Y, ALPHA, COLOR, VISIBLE, K0 = 0, 1, 5, 6, 7, 8, 13, 14
PANEL = (0, 0, 192, 64)


def isect(a, b):
    r = (max(a[0], b[0]), max(a[1], b[1]), min(a[2], b[2]), min(a[3], b[3]))
    return r if r[0] < r[2] and r[1] < r[3] else None


def tile_check(P):
    """pdp.check hook for TILEMAP layers (mirrors dp_tile.c dp_tile_check)."""
    def check(d, H, cb, ce, v):
        kind, blend, flags, x0, y0, x1, y1, aux0, aux1 = v[:9]
        p = v[24:36]
        tw, th = p[P.K0] & 255, (p[P.K0] >> 8) & 255
        if tw < 1 or th < 1 or blend != P.B_COPY or not v[9]:
            raise P.CheckError('TILEMAP: tile size / blend / sheet')
        if aux0 != TILE_ONE:
            if aux0 >= H['n_buffers']:
                raise P.CheckError('TILEMAP: map buffer slot')
            fmt, w, h, stride = struct.unpack_from('<BxHHH', d, H['buffer_dir_off'] + 16 * aux0)
            if fmt != P.A_IDX8 or p[P.K1] < 1 or p[P.K2] < 1 or p[P.K3] < 0 or p[P.K3] + p[P.K1] * p[P.K2] > stride * h:
                raise P.CheckError('TILEMAP: map outside its buffer')
    return check


def px_cost(w, h):
    return 1 + (max(0, min(4096, w)) * max(0, min(4096, h))) // 16


class Backend:
    def __init__(self, c, script, sheets, opt, inline):
        import dpvm as D
        self.c, self.D = c, D
        sb, eb, ssc = script
        cx = D.Compiler(c.sc, ssc, sb, eb, sheets, opt, inline)
        cx.warn = []
        cx.src = os.path.basename(c.dom)  # script errors read file:line (a package's: <package>/index.djs:line)
        try:
            cx.compile()
        except (D.Unsupported, D.O.AsmError) as ex:
            c.err(None, "script: %s" % ex)
        self.cx = cx
        self.by = {}
        self.qr = set(getattr(c.sc, 'qr_ids', ()))  # <qr> ids: prepare bakes the modules as rect children '<id>.<n>'
        for (u, p) in cx.cells:
            self.by.setdefault(u, []).append(p)
            k = cx.el[u]['kind']
            if (k == K_GROUP or cx.el[u]['id'] in self.qr) and p == VISIBLE and cx.el[u].get('hidden'):
                c.err(cx.el[u], "a group or <qr> hidden at the start that a script shows has no lowering (its children "
                                "are not drawn): start it visible and hide it in init()")
            if k == K_CANVAS:
                c.err(cx.el[u], "a script drives a canvas property: no lowering")
        self.nv = self.nt = 0
        self.tbytes = 1
        self.vslot, self.tslot, self.cv = {}, {}, {}
        self.plan = dict(canvas={}, array={}, cell_slot=[D.NONE] * len(cx.cells), tiles=[], text_slot=[0] * len(cx.texts))
        self.by_canvas = {sx.scr.canvas: sx for sx in cx.S if sx.scr.canvas is not None}
        self.cv_index = {sx.idx: i for i, sx in enumerate(sx for sx in cx.S if sx.scr.canvas is not None)}

    # ---- what the scene compiler asks
    def props(self, el):
        return self.by.get(el['uid'], ())

    def groups(self, el):
        """the ancestors whose script-driven properties reach every layer of el: (ancestor, property) pairs. A group's
        alpha / visible (rt.h rt_group); a <qr>'s x / y / alpha / visible (its modules: rect children baked by prepare)"""
        out = []
        for g in self.c.ancestors(el):
            ps = (ALPHA, VISIBLE) if g['kind'] == K_GROUP else (X, Y, ALPHA, VISIBLE) if g['id'] in self.qr else ()
            out += [(g, p) for p in self.props(g) if p in ps]
        return out

    def drives(self, el):
        """what el is lowered for: its own cells, and the ones of the <qr> it is a module of (a group's alpha /
        visible bind static layers)"""
        return tuple(self.props(el)) + tuple(p for g, p in self.groups(el) if g['kind'] != K_GROUP)

    def owns(self, el):
        return el['uid'] in self.by or el['uid'] in self.cx.text_ix or el['kind'] == K_CANVAS or bool(self.groups(el))

    def lower(self, slide, el):
        inh = self.groups(el)
        if el['kind'] == K_CANVAS:
            if inh:
                self.c.err(el, "a canvas inside group '%s', which a script fades or hides, has no lowering" % inh[0][0]['id'])
            return self.canvas(slide, el)
        drv = self.props(el)
        n0 = len(slide['layers'])
        if el['kind'] == K_TEXT and (el['uid'] in self.cx.text_ix or any(p in drv for p in (X, Y, SRC_X, SRC_Y))):
            self.text(slide, el)
        else:
            self.c.element_in(slide, el)
        for d in slide['layers'][n0:]:
            for p in drv:
                self.bind(d, el, p)
            for g, p in inh:  # alpha / visible of a group reach its children (rt.h rt_group)
                self.bind(d, g, p)

    # ---- slots
    def take(self, n):
        self.nv += n
        return self.nv - n

    def slot(self, uid, prop):
        if (uid, prop) not in self.vslot:
            self.vslot[(uid, prop)] = self.take(1)
            self.plan['cell_slot'][self.cx.cell_ix[(uid, prop)]] = self.vslot[(uid, prop)]
        return self.vslot[(uid, prop)]

    def text_slot(self, el):
        uid = el['uid']
        if uid not in self.tslot:
            self.tslot[uid] = self.nt
            self.plan['text_slot'][self.cx.text_ix[uid]] = self.nt
            self.nt += 1
            self.tbytes = max(self.tbytes, el['cap'])
        return self.tslot[uid]

    # ---- cells
    def bind(self, d, el, p):
        """the value slot of cell (el, p) drives this layer: param = add + mul * cell, equal to the layer's own
        value while the cell holds the element's initial value"""
        c, P, D = self.c, self.c.P, self.D
        sp, k, name = d['spec'], el['kind'], D.M.PROPS[p]
        text = sp.kind == 'text'
        mul = 65536
        if p in (X, Y) and (k in (K_RECT, K_IMAGE) or sp.kind == P.KIND_PARTICLES or (k == K_TEXT and text)):
            prm = P.P_X if p == X else P.P_Y
        elif p in (SRC_X, SRC_Y) and k == K_TEXT and text:
            prm, mul = (P.P_X if p == SRC_X else P.P_Y), -65536
        elif p == ALPHA:
            prm = P.P_ALPHA
        elif p == COLOR and ((k == K_RECT and sp.kind == P.KIND_SPRITE) or (text and d['refs'][1] is None)):
            prm = P.K0
        elif p == K0 and sp.kind == P.KIND_PARTICLES:  # e.restart(): the particle clock offset (ADR-0157 section 2)
            prm = P.K0
        elif p == VISIBLE:
            prm = P.P_VIS
            d['params'][prm] = self.cx.prop_init(el['uid'], p)
        else:
            c.err(el, "the script drives its property %s, which this kind of layer cannot follow" % name)
        if any(b[0] == prm for b in d.get('binds', ())):
            c.err(el, "the script drives %s of this element and of a layer under it (a group and its child): one of the "
                      "two" % name)
        tr = d['tracks'].get(prm)
        if tr is not None and tr.pieces:
            c.err(el, "the script drives %s and an animation (in: / out:, track, effect) moves the same value of its "
                      "layer: one of the two" % name)
        init, static = self.cx.prop_init(el['uid'], p), d['params'].get(prm, 0)
        add = 0
        if prm in (P.P_X, P.P_Y):
            add = static - init if mul > 0 else static + init
        elif (static & 0xFFFFFF if p == COLOR else static) != init:
            c.err(el, "the script drives %s, but its layer's value (%d) is not the element's (%d): a translucent parent "
                      "or an effect owns it" % (name, static, init))
        d.setdefault('binds', []).append((prm, self.slot(el['uid'], p), mul, add))

    # ---- a text a script writes or scrolls
    def text(self, slide, el):
        c, P, U = self.c, self.c.P, self.c.R._util
        live = el['uid'] in self.cx.text_ix
        style = el['style']
        align, valign, wrap, over = style & 3, (style >> 2) & 3, style & 16, (style >> 8) & 255
        if wrap or over:
            c.err(el, "a text a script writes or scrolls is one clipped line (no wrap, marquee, ellipsis, shrink)")
        if any(x['kind'] == 11 and x['parent'] == el['uid'] and x['param'] & 255 == 3 for x in c.sc.els):
            c.err(el, "an effect on a text a script writes or scrolls has no lowering")
        pal = c.parents_alpha(el, slide)
        m = c.motion(el, slide)
        if m['X'].varies() or m['Y'].varies() or any(k.startswith('slide') for k, _ in m['fx']):
            c.err(el, "a moving text a script writes or scrolls has no lowering")
        ebox = (el['x'], el['y'], el['x'] + el['w'], el['y'] + el['h'])
        drv = self.props(el)
        # a text the script moves (x / y): its layer may be anywhere on the panel (the element box moves with it)
        box = self.c.panel if X in drv or Y in drv else isect(ebox, self.c.panel)
        slot = self.text_slot(el) if live else None
        if box is None:
            return
        fnt = c.font(el['font'], el)
        lh = fnt.line_h
        ay = (0 if valign == 0 else (el['h'] - lh) // 2 if valign == 1 else el['h'] - lh) if lh <= el['h'] else 0
        ax, flags, chars = 0, 0, ''
        if not el['font']:  # 5x7: prepare aligns through the read position (sx, sy), style stays 0
            ax, ay = -el['sx'], ay - el['sy']
        if live:
            if align and isect(ebox, self.c.panel) != ebox:
                c.err(el, "aligned live text partly outside the panel has no lowering")
            flags = P.LF_ALIGN_C if align == 1 else P.LF_ALIGN_R if align == 2 else 0
        else:
            idx = fnt.resolve(el['text'].decode('utf-8'))
            tw = fnt.width(idx)
            ax += (el['w'] - tw) // 2 if align == 1 else (el['w'] - tw) if align == 2 else 0
            chars = fnt.chars(idx)
        tl = dict(font=fnt.pdp_font(P), chars=chars, color=el['color'], L=fnt.L)
        if live:
            tl['slot'] = slot
        sp = U.LSpec('text', P.B_OVER, flags=flags, params={P.K0: el['color']}, name='')
        c.layer(slide, sp, (ebox[0] + ax - fnt.L, ebox[1] + ay + fnt.r0), box, m, el, pal, text=tl)

    # ---- canvas
    def canvas(self, slide, el):
        c, P, U = self.c, self.c.P, self.c.R._util
        if el['uid'] not in self.cv:
            self.cv[el['uid']] = self.canvas_plan(el)
        bg, descs = self.cv[el['uid']]
        pal = c.parents_alpha(el, slide)
        if el['anims'] or any(a != 255 for a in pal):
            c.err(el, "a canvas with an animation, an in: / out: effect or a translucent parent has no lowering")
        ebox = (el['x'], el['y'], el['x'] + el['w'], el['y'] + el['h'])
        box = isect(ebox, self.c.panel)
        if box is None:
            return
        if bg:  # the background (rt_load: the surface starts with it)
            sp = U.LSpec(P.KIND_INDEXED, P.B_COPY, refs=[P.idx8_asset(1, 1, [0]), P.pal_asset([el['color']])],
                         flags=P.LF_WRAP, params={P.K0: 1}, name='')
            c.layer(slide, sp, ebox[:2], box, c.motion(el, slide), el, pal)
        for kw in descs:
            kw = dict(kw)
            binds, name, refs = kw.pop('binds', ()), kw.pop('name'), kw.pop('refs', ())
            text, params = kw.pop('text', None), kw.pop('params', None)
            sp = U.LSpec(kw.pop('kind'), kw.pop('blend'), refs=refs, params=params, name=name, **kw)
            slide['layers'].append(dict(spec=sp, box=box, params=dict(params or {}), tracks={}, loop=0, text=text,
                                        refs=([c.asset(a) for a in refs] + [None] * 4)[:4], mask=None,
                                        name=el['id'] + '.' + name, binds=[(p, s, 65536, 0) for p, s in binds]))

    def canvas_plan(self, e):
        """-> (draw the background rect, the layers of the canvas); fills plan['canvas'], ['array'], ['tiles']"""
        c, P, D, cx, plan = self.c, self.c.P, self.D, self.cx, self.plan
        sx = self.by_canvas.get(e['id'])
        # without tiles() under it the drawing buffer is opaque and index 0 is the canvas background
        solid = sx is not None and sx.uses & D.DRAW_BUF and not sx.uses & D.DRAW_TILE and e['alpha'] == 255
        descs = []
        if sx is None:
            return True, descs
        tw, th = e['param'] & 255, (e['param'] >> 8) & 255
        cv = dict(index=self.cv_index[sx.idx], buf_slot=0xFF, tw=tw, th=th, w=e['w'], h=e['h'], spr_slot0=0, spr_n=0,
                  spr_frames=0, txt_tslot0=0, txt_vslot0=0, txt_n=0, tile0=len(plan['tiles']), tile_n=0, txt_cap=0,
                  ink_slot=D.NONE)
        plan['canvas'][sx.idx] = cv
        sheet = None
        if sx.uses & (D.DRAW_SPR | D.DRAW_TILE):
            if not e.get('asset') or tw < 1 or th < 1:
                c.err(e, "sprite() / tiles() need a sheet (sheet=, sheet-size=, tile=)")
            name, _, sw, sh = e['asset']
            raw = c.sheet(name, 3 * sw * sh, e)
            sheet = (sw, sh, list(raw[:sw * sh]), list(raw[sw * sh:2 * sw * sh]), list(raw[2 * sw * sh:]))
        for arr, cols, rows in sx.tiles:
            if arr not in plan['array']:
                n = next(a['n'] for x in cx.S for i, a in enumerate(x.scr.arrays) if x.abase + i == arr)
                plan['array'][arr] = (c.newbuf(P.A_IDX8, n, 1, P.pal_asset([0] * 256)), self.take(1))
            buf, ver = plan['array'][arr]
            s0 = self.take(3)
            descs.append(dict(kind=P.KIND_TILEMAP, blend=P.B_COPY, refs=[P.rgb_asset(*sheet)], aux0=buf, name='tiles',
                              params={P.K0: tw | th << 8, P.K1: cols, P.K2: rows, P.P_VIS: 0},
                              binds=[(P.P_X, s0), (P.P_Y, s0 + 1), (P.P_VIS, s0 + 2), (P.K7, ver)]))
            plan['tiles'].append(dict(slot0=s0, cost=cols * rows * px_cost(tw, th)))
        cv['tile_n'] = len(sx.tiles)
        if sx.uses & D.DRAW_BUF:
            pal = P.pal_asset(([e['color'] if solid else 0] + sx.palette + [0] * 256)[:256])
            cv['buf_slot'] = c.newbuf(P.A_IDX8, e['w'], e['h'], pal)
            if solid:
                descs.append(dict(kind=P.KIND_BUFFER, blend=P.B_COPY, aux0=cv['buf_slot'], name='buffer'))
            else:
                cv['ink_slot'] = self.take(1)
                descs.append(dict(kind=P.KIND_BUFFER, blend=P.B_OVER, flags=P.LF_IDX0T, aux0=cv['buf_slot'],
                                  name='buffer', params={P.P_VIS: 0}, binds=[(P.P_VIS, cv['ink_slot'])]))
        if sx.spr_n:
            sw, sh, r, g, b = sheet
            a = [0 if (r[i] << 16 | g[i] << 8 | b[i]) == SHEET_KEY else 255 for i in range(sw * sh)]
            keyed = P.rgba_asset(sw, sh, r, g, b, a, spans=False)
            cv['spr_slot0'], cv['spr_n'], cv['spr_frames'] = self.nv, sx.spr_n, (sw // tw) * (sh // th)
            for i in range(sx.spr_n):
                s0 = self.take(3)
                descs.append(dict(kind=P.KIND_TILEMAP, blend=P.B_COPY, refs=[keyed], aux0=TILE_ONE, name='sprite',
                                  params={P.K0: tw | th << 8, P.K4: -1},
                                  binds=[(P.P_X, s0), (P.P_Y, s0 + 1), (P.K4, s0 + 2)]))
        if sx.txt_n:
            cv['txt_tslot0'], cv['txt_vslot0'], cv['txt_n'], cv['txt_cap'] = self.nt, self.nv, sx.txt_n, sx.txt_cap
            self.tbytes = max(self.tbytes, sx.txt_cap)
            font = c.font(0, e).pdp_font(P)
            for i in range(sx.txt_n):
                s0 = self.take(3)
                descs.append(dict(kind='text', blend=P.B_OVER, name='text', params={P.K0: 0xFFFFFF},
                                  text=dict(font=font, chars='', slot=self.nt),
                                  binds=[(P.P_X, s0), (P.P_Y, s0 + 1), (P.K0, s0 + 2)]))
                self.nt += 1
        return not solid, descs

    # ---- after every slide
    def finish(self):
        c, cx = self.c, self.cx
        for sx in cx.S:  # a hidden canvas: its script still runs, on slots no layer reads
            if sx.scr.canvas is not None and sx.idx not in self.plan['canvas']:
                e = next((e for e in c.sc.els if e['kind'] == K_CANVAS and e['id'] == sx.scr.canvas), None)
                if e is None:
                    c.err(None, "script for canvas '%s': canvas element not found" % sx.scr.canvas)
                self.cv[e['uid']] = self.canvas_plan(e)
        for uid in cx.texts:  # a live text that is never drawn
            self.text_slot(cx.el[uid])
        if self.nv > 256:
            c.err(None, '%d value slots needed, the display processor binds at most 256 (dp_bind_t.slot is a byte)'
                  % self.nv)
        self.plan['n_values'], self.plan['n_text'] = self.nv, self.nt

    def dpv(self, pdp):
        """-> (.dpv bytes, VM RAM bytes) for the .pdp just built"""
        try:
            return self.D.write_dpv(self.cx, self.plan, struct.unpack_from('<I', pdp, 4)[0])
        except self.D.Unsupported as ex:
            self.c.err(None, "script: %s" % ex)
