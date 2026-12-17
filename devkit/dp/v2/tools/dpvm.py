#!/usr/bin/env python3
"""dpvm.py: DOM Script -> register bytecode for the display processor's script VM (v2/src/dp_vm.c, V2_VM.md).

This file is the script backend of the scene compiler v2/compiler/dom2pdp.py (ADR-0141 section 2: one path):
dom2pdp lays the scene out and lowers it, Compiler here compiles the scripts on the same element tree and names the
property cells, live texts and canvases they drive, v2/compiler/cells.py gives them slots, write_dpv writes the .dpv.

  dpvm.py compile scene.dom -o out/name [--sheet NAME=file.bin ...] [-O0|-O1|-O2] [--map] [--no-inline]
      = dom2pdp.py scene.dom -o out/name --embed: out/name.pdp, out/name.dpv, out/name.json (report; "vm": sizes and
      counts of the script program); --map also out/name.map (globals, arrays, functions, listing).
      --script-only: only say whether the script lowers (no scene, no files).
  --sheet: a sprite sheet the host provides (planar R, G, B bytes, w*h each; vm_cmp sheet dumps the test ones).

The language is not forked: dom/prepare.py lays the scene out and dom/script.py parses and checks the scripts; this
file takes script.py's checked tree (the one rt_script.c interprets) and compiles it:
  tree passes   constant folding and propagation (constants, never-written globals, properties nobody writes),
                compile-time evaluation of pure helpers and pure functions, inlining, value-range analysis
                (array bounds proofs, / and % by powers of two), colour -> palette index for the drawing buffer
  IR passes     dpvm_opt.py: local value numbering, load forwarding, dead code, loop-invariant hoisting, immediate
                forms, fused compare-and-branch, register allocation
Everything is resolved to an index; the output is deterministic (same input bytes -> same output bytes).
"""
import json
import os
import re
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'dom'))
import dpvm_opt as O  # noqa: E402
import prepare as PR  # noqa: E402

M = PR.script_module()  # dom/script.py: node kinds, helpers, compile_scene
I32_MIN, I32_MAX, FULL = O.I32_MIN, O.I32_MAX, (O.I32_MIN, O.I32_MAX)
NONE = 0xFFFF
INLE = 100  # this compiler's node: an inlined call (kids: statements; aux: result local; val: inline id)
OPNAME = {1: 'ADD', 2: 'SUB', 3: 'MUL', 4: 'DIV', 5: 'MOD', 6: 'AND', 7: 'OR', 8: 'XOR', 9: 'SHL', 10: 'SHR', 11: 'EQ',
          12: 'NE', 13: 'LT', 14: 'LE', 15: 'GT', 16: 'GE', 17: 'LAND', 18: 'LOR', 19: 'MULQ', 20: 'DIVQ'}
OPNUM = {v: k for k, v in OPNAME.items()}
STRK = set(range(48, 56))  # string expression kinds
H = {k: v[0] for k, v in M.HELPERS.items()}
HNAME = {}
for _k, _v in M.HELPERS.items():
    HNAME.setdefault(_v[0], _k)
PURE_H = {H['abs'], H['min'], H['max'], H['clamp'], H['muldiv'], H['hit'], H['lerp'], H['mix'], H['sin'], H['cos'],
          H['rgb']}
DRAW_BUF, DRAW_SPR, DRAW_TXT, DRAW_TILE = 1, 2, 4, 8  # dp_vm_internal.h DPVM_BK_*
PROP_RANGE = {2: (0, 32767), 3: (0, 32767), 7: (0, 255), 8: (0, 0xFFFFFF), 11: (0, 32767), 12: (0, 32767), 13: (0, 1),
              14: (0, I32_MAX)}  # 14: k0, the clock offset of a <particles> layer (ms; e.restart())
SIN_Q = [int(x) for x in re.search(r'SIN_Q\[91\] = \{(.*?)\}', open(os.path.join(HERE, '..', 'src', 'dp_vm.c')).read(),
                                    re.S).group(1).replace('\n', ' ').split(',') if x.strip()]


class Unsupported(Exception):
    """A construct this compiler does not lower (the message names it and the .dom line)."""


class T:
    __slots__ = ('k', 'aux', 'val', 'kids', 'line', 'safe', 'trip', 'cand')

    def __init__(self, k, aux=0, val=0, kids=None, line=0):
        self.k, self.aux, self.val, self.kids, self.line, self.safe, self.trip = k, aux, val, kids or [], line, False, None
        self.cand = None  # a handle node (esetp, esett, eprop, epref): the elements its handle can be (Script.handles)

    def copy(self):
        n = T(self.k, self.aux, self.val, [c.copy() for c in self.kids], self.line)
        n.cand = self.cand
        return n


def is_int(n):  # an int32 expression (not a string, not an array / property reference)
    return n.k < 48 or n.k == INLE


LOC = ['']  # source files of the scripts being compiled: [0] the scene (.dom), then one per module (.djs)


def conv(n, tag=0):  # tag: index in LOC of the file the tree was written in, kept above the line number
    return T(n.kind, n.aux, n.val, [conv(c, tag) for c in n.kids], n.line | tag << 20)


def at(line):
    """'file:line' of a node's line (LOC), 'line N' when the file is not known."""
    f = LOC[line >> 20] if line >> 20 < len(LOC) else ''
    return '%s:%d' % (f, line & 0xFFFFF) if f else 'line %d' % (line & 0xFFFFF)


def modfile(mod):
    """Index in LOC of the file of a script.py Module (None / the root: the scene)."""
    key = getattr(mod, 'key', None) or ''
    # ponytail: a package's script is taken to be index.djs (lumix.json "script" is not read here)
    f = key[4:] + '/index.djs' if key.startswith('pkg:') else os.path.basename(key[5:]) if key.startswith('file:') else ''
    if not f:
        return 0
    if f not in LOC:
        LOC.append(f)
    return LOC.index(f)


def const(v, line=0):
    return T(M.N_CONST, 0, O.s32(v), [], line)


def walk(n):
    yield n
    for c in n.kids:
        yield from walk(c)


def clampi(v):
    return max(I32_MIN, min(I32_MAX, v))


def clampv(prop, v):  # rt.c clampv
    if prop == 8:
        return v & 0xFFFFFF
    if prop == 13:
        return int(v != 0)
    lo, hi = PROP_RANGE.get(prop, (-32768, 32767))
    return max(lo, min(hi, v))


def sin_q(deg):
    a = deg % (360 << 16)
    d, f = a >> 16, a & 0xFFFF
    q, r = d // 90, d % 90
    y0, y1 = (SIN_Q[90 - r], SIN_Q[89 - r]) if q & 1 else (SIN_Q[r], SIN_Q[r + 1])
    y = y0 + O.tdiv((y1 - y0) * f, 65536)
    return -y if q >= 2 else y


def lerp_q(a, b, t):
    t = max(0, min(65536, t))
    return clampi(a + O.tdiv((b - a) * t, 65536))


def ev_bin(op, a, b):
    n = OPNAME[op]
    if n == 'GT': return int(a > b)
    if n == 'GE': return int(a >= b)
    if n == 'LAND': return int(bool(a) and bool(b))
    if n == 'LOR': return int(bool(a) or bool(b))
    return O.binop(n, a, b)


def ev_un(u, a):
    if u == M.U_NEG: return O.s32(-a)
    if u == M.U_NOT: return int(a == 0)
    if u == M.U_BNOT: return ~a
    if u in (M.U_I2F, M.U_FIX): return O.s32(a << 16)
    if u == M.U_CAST: return a
    return a >> 16


def ev_helper(h, v):
    """A pure helper on constants (rt_script.c helper()); None = faults / not foldable."""
    if h == H['abs']: return O.unop('ABS', v[0])
    if h == H['min']: return min(v[0], v[1])
    if h == H['max']: return max(v[0], v[1])
    if h == H['clamp']: return v[1] if v[0] < v[1] else v[2] if v[0] > v[2] else v[0]
    if h == H['muldiv']: return None if v[2] == 0 else clampi(O.tdiv(v[0] * v[1], v[2]))
    if h == H['hit']: return int(v[0] < v[4] + v[6] and v[4] < v[0] + v[2] and v[1] < v[5] + v[7] and v[5] < v[1] + v[3])
    if h == H['lerp']: return lerp_q(v[0], v[1], v[2])
    if h == H['mix']: return sum(lerp_q((v[0] >> s) & 255, (v[1] >> s) & 255, v[2]) << s for s in (0, 8, 16))
    if h == H['sin']: return sin_q(v[0])
    if h == H['cos']: return sin_q(v[0] + (90 << 16))
    if h == H['rgb']: return (max(0, min(255, v[0])) << 16) | (max(0, min(255, v[1])) << 8) | max(0, min(255, v[2]))
    return None


class GiveUp(Exception):
    pass


class Unit:
    """Something compiled to one VM function: a script function or a binding."""

    def __init__(self, name, npar, nloc, body, ret='void', kind='fn'):
        self.name, self.npar, self.nloc, self.body, self.ret, self.kind = name, npar, nloc, body, ret, kind
        self.vm = None  # VM function index


class Script:
    """One <script> being compiled."""

    def __init__(self, cx, scr):
        self.cx, self.scr, self.idx = cx, scr, scr.idx
        self.fn = [Unit(f['name'], len(f['params']), len(f['locals']), conv(f['body'], modfile(f.get('mod'))), f['ret'])
                   for f in scr.funcs]
        self.calls = [sorted(f['calls']) for f in scr.funcs]
        written = set()
        for f in scr.funcs:
            written |= {w[1] for w in f['writes'] if w[0] == 'g'}
        self.constg = {i: g['init'] for i, g in enumerate(scr.globals)
                       if (g.get('const') or i not in written) and 'decl' not in g and not g.get('ro')}
        self.pure = {}
        self.ninl = 0
        self.palette = []  # colours of the drawing buffer; palette index = position + 1 (0 = transparent)
        self.tiles = []    # (global array, cols, rows) per tiles() call site
        self.uses = 0      # DRAW_* bits
        self.idxq = []     # colour variables that hold a palette index: ('g', i), ('a', i), ('l', unit, slot)
        self.ginit, self.ainit = {}, {}  # their initial values as palette indices (write_dpv)

    # ---- purity and compile-time evaluation
    def is_pure(self, fi):
        if fi not in self.pure:
            self.pure[fi] = False  # (no recursion in the language; this only guards)
            ok = True
            for n in walk(self.fn[fi].body):
                k = n.k
                if k in (M.N_SETG, M.N_SETA, M.N_SETP, M.N_SETT, M.N_SETS, M.N_AFTER, M.N_GLOBAL, M.N_AGET, M.N_PROP,
                         M.N_STREQ, M.N_NATIVE, INLE) or k in STRK or k in M.V1_KINDS or k >= 56:
                    ok = False
                elif k == M.N_HELPER and n.val not in PURE_H:
                    ok = False
                elif k == M.N_CALL and not self.is_pure(n.val):
                    ok = False
            self.pure[fi] = ok
        return self.pure[fi]

    def ceval(self, fi, args, fuel):
        """Run pure function fi on constants with the tree semantics of rt_script.c. GiveUp: fault or too long."""
        f = self.fn[fi]
        loc = [0] * f.nloc
        loc[:len(args)] = args

        class Ret(Exception):
            pass

        def ev(n):
            fuel[0] -= 1
            if fuel[0] < 0:
                raise GiveUp()
            k = n.k
            if k == M.N_CONST: return n.val
            if k == M.N_LOCAL: return loc[n.val]
            if k == M.N_BIN:
                if n.aux == 17: return int(ev(n.kids[0]) != 0 and ev(n.kids[1]) != 0)
                if n.aux == 18: return int(ev(n.kids[0]) != 0 or ev(n.kids[1]) != 0)
                a = ev(n.kids[0])
                r = ev_bin(n.aux, a, ev(n.kids[1]))
                if r is None:
                    raise GiveUp()
                return r
            if k == M.N_UN: return ev_un(n.aux, ev(n.kids[0]))
            if k == M.N_COND: return ev(n.kids[1]) if ev(n.kids[0]) else ev(n.kids[2])
            if k == M.N_CALL: return self.ceval(n.val, [ev(c) for c in n.kids], fuel)
            if k == M.N_HELPER:
                r = ev_helper(n.val, [ev(c) for c in n.kids])
                if r is None:
                    raise GiveUp()
                return r
            raise GiveUp()

        def ex(n):  # 0 next, 1 break, 2 continue
            fuel[0] -= 1
            if fuel[0] < 0:
                raise GiveUp()
            k = n.k
            if k in (M.N_BLOCK, M.N_CASE):
                for c in n.kids:
                    r = ex(c)
                    if r:
                        return r
            elif k == M.N_EXPR:
                ev(n.kids[0])
            elif k == M.N_SETL:
                v = ev(n.kids[0])
                op = n.aux & 0x3F
                if op:
                    v = ev_bin(op, loc[n.val], v)
                    if v is None:
                        raise GiveUp()
                loc[n.val] = v
            elif k == M.N_IF:
                if ev(n.kids[0]):
                    return ex(n.kids[1])
                if len(n.kids) == 3:
                    return ex(n.kids[2])
            elif k in (M.N_WHILE, M.N_DO, M.N_FOR):
                if k == M.N_FOR:
                    ex(n.kids[0])
                cond, body = (n.kids[1], n.kids[3]) if k == M.N_FOR else (n.kids[0], n.kids[1]) if k == M.N_WHILE \
                    else (n.kids[1], n.kids[0])
                first = k == M.N_DO
                while first or ev(cond):
                    first = False
                    if ex(body) == 1:
                        break
                    if k == M.N_FOR:
                        ex(n.kids[2])
            elif k == M.N_SWITCH:
                v = ev(n.kids[0])
                cs = n.kids[1:]
                st = next((j for j, c in enumerate(cs) if not c.aux and c.val == v), None)
                if st is None:
                    st = next((j for j, c in enumerate(cs) if c.aux), None)
                if st is not None:
                    for c in cs[st:]:
                        r = ex(c)
                        if r == 1:
                            break
                        if r:
                            return r
            elif k == M.N_BREAK:
                return 1
            elif k == M.N_CONTINUE:
                return 2
            elif k == M.N_RETURN:
                raise Ret(ev(n.kids[0]) if n.kids else 0)
            elif k != M.N_NOP:
                raise GiveUp()
            return 0
        try:
            ex(f.body)
        except Ret as r:
            return r.args[0]
        return 0

    # ---- folding
    def fold(self, n):
        cx = self.cx
        n.kids = [self.fold(c) for c in n.kids]
        k, kd = n.k, n.kids
        cv = [c.val if c.k == M.N_CONST else None for c in kd]
        if k == M.N_GLOBAL and n.val in self.constg:
            cx.stat['const_globals'] += 1
            return const(self.constg[n.val], n.line)
        if k == M.N_PROP:
            cell = cx.cell_of(self.scr.elems[n.val], n.aux, create=False)
            if cell is None:
                return const(cx.prop_init(self.scr.elems[n.val], n.aux), n.line)
        if k == M.N_BIN:
            if None not in cv:
                r = ev_bin(n.aux, cv[0], cv[1])
                if r is not None:
                    return const(r, n.line)
            elif n.aux == 17 and cv[0] is not None:  # constant && x
                return const(0, n.line) if not cv[0] else T(M.N_BIN, 12, 0, [kd[1], const(0)], n.line)
            elif n.aux == 18 and cv[0] is not None:
                return const(1, n.line) if cv[0] else T(M.N_BIN, 12, 0, [kd[1], const(0)], n.line)
        elif k == M.N_UN and cv[0] is not None:
            return const(ev_un(n.aux, cv[0]), n.line)
        elif k == M.N_UN and n.aux == M.U_CAST:
            return kd[0]
        elif k == M.N_COND and cv[0] is not None:
            return kd[1] if cv[0] else kd[2]
        elif k == M.N_SCOND and cv[0] is not None:
            return kd[1] if cv[0] else kd[2]
        elif k == M.N_HELPER:
            if n.val == H['len'] and kd[0].k == M.N_AREF:
                return const(self.scr.arrays[kd[0].val]['n'], n.line)
            if n.val in PURE_H and None not in cv:
                r = ev_helper(n.val, cv)
                if r is not None:
                    cx.stat['folded_helpers'] += 1
                    return const(r, n.line)
        elif k == M.N_CALL and None not in cv and cx.opt >= 1 and self.is_pure(n.val):
            try:
                r = self.ceval(n.val, cv, [20000])
                cx.stat['folded_calls'] += 1
                return const(r, n.line)
            except GiveUp:
                pass
        elif k == M.N_IF and cv[0] is not None:
            return kd[1] if cv[0] else kd[2] if len(kd) == 3 else T(M.N_NOP, line=n.line)
        elif k == M.N_WHILE and cv[0] == 0:
            return T(M.N_NOP, line=n.line)
        elif k == M.N_EXPR and kd[0].k in (M.N_CONST, M.N_LOCAL, M.N_GLOBAL):
            return T(M.N_NOP, line=n.line)
        elif k in (M.N_BLOCK, M.N_CASE):
            out = []
            for c in kd:
                if c.k == M.N_NOP:
                    continue
                out.append(c)
                if c.k in (M.N_RETURN, M.N_BREAK, M.N_CONTINUE):
                    break
            n.kids = out
        return n

    # ---- inlining
    def size(self, fi):
        return sum(1 for _ in walk(self.fn[fi].body))

    def expand(self, n, U):
        """Replace calls of inlinable functions in tree n of unit U by INLE nodes (callees are expanded first)."""
        n.kids = [self.expand(c, U) for c in n.kids]
        if n.k != M.N_CALL or n.val not in self.inl:
            return n
        f = self.fn[n.val]
        base = U.nloc
        U.nloc += f.nloc + 1
        res = base + f.nloc
        self.cx.inl_id += 1
        iid = self.cx.inl_id
        body = f.body.copy()
        for m in walk(body):
            if m.k in (M.N_LOCAL, M.N_SETL, M.N_SLOC, M.N_SETSR, M.N_AGETR, M.N_AREFL):  # val: a local slot
                m.val += base
            elif m.k == INLE:  # a copy of an inlined call: its own id, so that ids stay unique in a unit
                m.aux += base
                self.cx.inl_id += 1
                for r in walk(m):
                    if r.k == M.N_RETURN and r.aux == -1 and r.val == m.val:
                        r.val = -self.cx.inl_id
                m.val = self.cx.inl_id
        for m in walk(body):
            if m.k == M.N_RETURN and m.aux == -1 and m.val < 0:
                m.val = -m.val
            elif m.k == M.N_RETURN and m.aux != -1:
                m.aux, m.val = -1, iid  # aux -1: return of an inlined call, val: which one
        st = [T(M.N_SETL, M.SET_LET, base + i, [a], n.line) for i, a in enumerate(n.kids)]
        st += [T(M.N_SETL, M.SET_LET, base + i, [const(0)], n.line) for i in range(len(n.kids), f.nloc)]
        self.ninl += 1
        return T(INLE, res, iid, st + [body], n.line)

    @staticmethod
    def constprop(root):
        """A constant argument whose parameter the callee never writes is the constant itself in the inlined body, also
        through nested calls (outer call first). A colour argument must be known at compile time (colidx), and the folder
        then sees through the call."""
        def subst(p, v, c):
            for j, k in enumerate(p.kids):
                if k.k == M.N_LOCAL and k.val == v:
                    p.kids[j] = c.copy()
                    continue
                # a str / array parameter is a reference known at every call: the parameter becomes what it refers to
                if k.val == v and k.k == M.N_SLOC and c.k == M.N_SREF:
                    k = p.kids[j] = T(M.N_SVAR, 0, c.val & 0xFFFF, [], k.line) if c.aux else \
                        T(M.N_STR, (c.val >> 16) & 0xFF, c.val & 0xFFFF, [], k.line)
                elif k.val == v and k.k == M.N_SETSR and c.k == M.N_SREF and c.aux:
                    k.k, k.val = M.N_SETS, c.val & 0xFFFF
                elif k.val == v and k.k in (M.N_AGETR, M.N_AREFL) and c.k == M.N_CONST:
                    k.k, k.val = (M.N_AGET if k.k == M.N_AGETR else M.N_AREF), c.val
                subst(k, v, c)
        for n in [m for m in walk(root) if m.k == INLE]:
            body = n.kids[-1]
            for s in n.kids[:-1]:
                if s.k == M.N_SETL and s.kids[0].k in (M.N_CONST, M.N_SREF) and not any(m.k == M.N_SETL and m.val == s.val for m in walk(body)):
                    subst(body, s.val, s.kids[0])
        return root

    def plan_inline(self, entries, force):
        """Which functions are inlined (self.inl) and which stay as VM functions; expands the trees."""
        cx = self.cx
        ncall = {}
        for u in self.fn + self.extra:
            for m in walk(u.body):
                if m.k == M.N_CALL:
                    ncall[m.val] = ncall.get(m.val, 0) + 1
        self.inl = set()
        if cx.inline:
            for fi in range(len(self.fn)):
                if fi in force or self.size(fi) <= cx.inline_max or (ncall.get(fi, 0) == 1 and fi not in entries):
                    self.inl.add(fi)
        else:
            self.inl = set(force)
        done = set()

        def go(fi):  # callees first
            if fi in done:
                return
            done.add(fi)
            for c in self.calls[fi]:
                go(c)
            self.fn[fi].body = self.constprop(self.expand(self.fn[fi].body, self.fn[fi]))
        for fi in range(len(self.fn)):
            go(fi)
        for u in self.extra:
            u.body = self.constprop(self.expand(u.body, u))
        live, todo = set(), sorted(entries)
        while todo:
            fi = todo.pop()
            if fi in live:
                continue
            live.add(fi)
            todo += [m.val for m in walk(self.fn[fi].body) if m.k == M.N_CALL]
            todo += [m.val for m in walk(self.fn[fi].body) if m.k == M.N_AFTER]
        for u in self.extra:
            for m in walk(u.body):
                if m.k == M.N_CALL and m.val not in live:
                    todo.append(m.val)
        while todo:
            fi = todo.pop()
            if fi not in live:
                live.add(fi)
                todo += [m.val for m in walk(self.fn[fi].body) if m.k in (M.N_CALL, M.N_AFTER)]
        return sorted(live)

    # ---- colour -> palette index (drawing buffer)
    def pal(self, c, line=0):
        c &= 0xFFFFFF
        if c not in self.palette:
            self.palette.append(c)
        if len(self.palette) > 255:
            raise Unsupported('%s: more than 255 colours drawn into one canvas' % at(line))
        return self.palette.index(c) + 1

    def colidx(self, n, what, U=None):
        """The palette index of a drawn colour. A variable or an array element read here holds an index from now on
        (idxq; colvars turns every value stored into it into an index)."""
        if n.k == M.N_CONST:
            return const(self.pal(n.val, n.line), n.line)
        if n.k == M.N_COND:
            n.kids[1], n.kids[2] = self.colidx(n.kids[1], what, U), self.colidx(n.kids[2], what, U)
            return n
        if n.k == INLE:
            for m in walk(n):
                if m.k == M.N_RETURN and m.aux == -1 and m.val == n.val and m.kids:
                    m.kids[0] = self.colidx(m.kids[0], what, U)
            return n
        key = self.colkey(n, U)
        if key is not None:
            if key not in self.idxq:
                self.idxq.append(key)
            return n
        raise Unsupported('%s: the colour of %s must be known at compile time (constants, ?:, functions returning them, '
                          'variables and arrays that only ever hold those): the drawing layer is an indexed buffer of at '
                          'most 255 colours, so a colour computed at run time (rgb(), mix(), a param) cannot be drawn'
                          % (at(n.line), what))

    @staticmethod
    def colkey(n, U):
        if n.k == M.N_LOCAL and U is not None: return ('l', U, n.val)
        if n.k == M.N_GLOBAL: return ('g', n.val)
        if n.k == M.N_AGET: return ('a', n.val)
        return None

    def colvars(self, units):
        """Every colour variable drawn into the canvas holds palette indices: its initial value and every value stored
        into it become indices (which may name more variables), then colcheck: nothing else reads it."""
        scr, done = self.scr, 0
        while done < len(self.idxq):
            key = self.idxq[done]
            done += 1
            if key[0] == 'g':
                g = scr.globals[key[1]]
                if 'decl' in g or g.get('ro'):
                    raise Unsupported("the colour '%s' is a param / data value, known only at run time: it cannot be "
                                      "drawn into a canvas (indexed buffer)" % g['name'])
                self.ginit[key[1]] = self.pal(g['init'])
            elif key[0] == 'a':
                a = scr.arrays[key[1]]
                v = struct.unpack_from('<%di' % a['n'], scr.data, a['init']) if a.get('init') is not None else [0] * a['n']
                self.ainit[key[1]] = struct.pack('<%di' % a['n'], *[self.pal(x) for x in v])
            for u in units:
                for m in walk(u.body):
                    j = None
                    if m.k == M.N_SETL and key == ('l', u, m.val) or m.k == M.N_SETG and key == ('g', m.val):
                        j = 0
                    elif m.k == M.N_SETA and key == ('a', m.val):
                        j = 1
                    elif m.k == M.N_HELPER and m.val == H['setall'] and m.kids[0].k == M.N_AREF and key == ('a', m.kids[0].val):
                        j = 1
                    if j is not None:
                        if m.k != M.N_HELPER and m.aux & 0x3F:
                            raise Unsupported('%s: a drawn colour cannot be computed (compound assignment)' % at(m.line))
                        m.kids[j] = self.colidx(m.kids[j], 'a variable drawn into the canvas', u)
        if self.idxq:
            self.colcheck(units)

    def colcheck(self, units):
        idx, ctxids = set(self.idxq), set()

        def visit(n, u, ctx):
            k, kd = n.k, n.kids
            key = self.colkey(n, u)
            if key in idx and not ctx:
                raise Unsupported('%s: this colour variable is drawn into the canvas, so it holds a palette index: it '
                                  'cannot also be read as a value (compared, computed with, given to an element or a '
                                  'function that is not inlined); keep a second variable for that' % at(n.line))
            if k == M.N_COND:
                visit(kd[0], u, False), visit(kd[1], u, ctx), visit(kd[2], u, ctx)
            elif k == INLE:
                if ctx:
                    ctxids.add(n.val)
                for c in kd:
                    visit(c, u, False)
            elif k == M.N_RETURN and n.aux == -1 and kd:
                visit(kd[0], u, n.val in ctxids)
            elif k == M.N_HELPER and HNAME.get(n.val) in ('clear', 'fill', 'pixel'):
                for c in kd[:-1]:
                    visit(c, u, False)
                visit(kd[-1], u, True)
            elif k == M.N_HELPER and n.val == H['setall'] and kd[0].k == M.N_AREF:
                visit(kd[1], u, ('a', kd[0].val) in idx)
            elif k == M.N_SETL:
                visit(kd[0], u, ('l', u, n.val) in idx)
            elif k == M.N_SETG:
                visit(kd[0], u, ('g', n.val) in idx)
            elif k == M.N_SETA:
                visit(kd[0], u, False), visit(kd[1], u, ('a', n.val) in idx)
            else:
                for c in kd:
                    visit(c, u, False)
        for u in units:
            visit(u.body, u, False)

    # ---- element handles (el values: the script's element table index, -1 = none)
    def handles(self):
        """Which elements the handle of every esetp / esett / eprop / epref node can be (n.cand, sorted table indices):
        a flow-insensitive pass over the checked trees, parameters through every call."""
        scr, P = self.scr, {}
        ne = len(scr.elems)
        if not any(n.k in (M.N_ESETP, M.N_ESETT, M.N_EPROP, M.N_EPREF) for u in self.fn for n in walk(u.body)):
            return
        for i, a in enumerate(scr.arrays):
            if a['ty'] == 'el' and a.get('init') is not None:
                P[('a', i)] = set(struct.unpack_from('<%di' % a['n'], scr.data, a['init']))
        for i, g in enumerate(scr.globals):
            P[('g', i)] = {g['init']}

        def poss(n, fi):
            k = n.k
            if k == M.N_CONST: return {n.val}
            if k == M.N_LOCAL: return P.get(('l', fi, n.val), set())
            if k == M.N_GLOBAL: return P.get(('g', n.val), set())
            if k == M.N_AGET: return P.get(('a', n.val), set())
            if k == M.N_AGETR:  # an array parameter: every array it can be
                return set().union(*[P.get(('a', a), set()) for a in P.get(('l', fi, n.val), ())])
            if k == M.N_COND: return poss(n.kids[1], fi) | poss(n.kids[2], fi)
            if k == M.N_CALL: return P.get(('r', n.val), set())
            return set()
        ch = True

        def add(key, vals):
            nonlocal ch
            if not vals <= P.setdefault(key, set()):
                P[key] |= vals
                ch = True
        while ch:
            ch = False
            for fi, u in enumerate(self.fn):
                for n in walk(u.body):
                    if n.k == M.N_SETL: add(('l', fi, n.val), poss(n.kids[0], fi))
                    elif n.k == M.N_SETG: add(('g', n.val), poss(n.kids[0], fi))
                    elif n.k == M.N_SETA: add(('a', n.val), poss(n.kids[1], fi))
                    elif n.k == M.N_RETURN and n.kids: add(('r', fi), poss(n.kids[0], fi))
                    elif n.k == M.N_CALL:
                        for j, c in enumerate(n.kids):
                            add(('l', n.val, j), poss(c, fi))
        for fi, u in enumerate(self.fn):
            for n in walk(u.body):
                if n.k in (M.N_ESETP, M.N_ESETT, M.N_EPROP, M.N_EPREF):
                    n.cand = sorted(x for x in poss(n.kids[0], fi) if 0 <= x < ne)

    def dehandle(self, n, U):
        """Handle nodes become the plain element nodes: of the one element when the handle is a constant by now, else a
        chain of comparisons over the elements it can be (n.cand). No element (none, -1): nothing happens, a read is 0
        (rt_script.c stopped the script there)."""
        n.kids = [self.dehandle(c, U) for c in n.kids]
        k, kd, line = n.k, n.kids, n.line
        if k == M.N_ESETP:
            h, make, expr = kd[0], lambda c, v: T(M.N_SETP, n.aux, c | n.val << 16, [v], line), False
        elif k == M.N_ESETT:
            texts = {c for c in n.cand or () if self.cx.el[self.scr.elems[c]]['kind'] == M.K_TEXT}
            if kd[0].k == M.N_CONST and kd[0].val in (n.cand or ()) and kd[0].val not in texts:
                self.cx.text_of(self.scr.elems[kd[0].val])  # raises: text set on a non-text element
            n.cand = sorted(texts)
            h, make, expr = kd[0], lambda c, v: T(M.N_SETT, 0, c, [kd[1].copy()], line), False
        elif k == M.N_EPROP:
            h, make, expr = kd[0], lambda c, v: T(M.N_PROP, n.aux, c, [], line), True
        elif k == M.N_HELPER and kd and kd[0].k == M.N_EPREF:
            p, n.cand = kd[0], kd[0].cand
            h, expr = p.kids[0], True
            ret = HNAME.get(n.val) == 'done'
            make = lambda c, v: T(M.N_HELPER, n.aux, n.val, [T(M.N_PREF, p.aux, c, [], line)] + [x.copy() for x in kd[1:]], line)
        else:
            return n
        if k != M.N_HELPER:
            ret = expr
        self.dehandled = True
        if n.cand is None:  # not in a function (a binding): a read of any element
            n.cand = list(range(len(self.scr.elems)))
        cand = n.cand
        if h.k == M.N_CONST:
            if h.val not in cand:
                return const(0, line) if expr else T(M.N_NOP, line=line)
            return make(h.val, kd[1] if k == M.N_ESETP else None)
        # ponytail: a linear chain, one comparison per candidate element; a jump table if scenes pass ~30 handles
        th = U.nloc
        U.nloc += 1
        st = [T(M.N_SETL, M.SET_LET, th, [h], line)]
        v = None
        if k == M.N_ESETP:  # the value once, after the handle (rt_script.c order)
            v = T(M.N_LOCAL, 0, U.nloc, [], line)
            st.append(T(M.N_SETL, M.SET_LET, U.nloc, [kd[1]], line))
            U.nloc += 1
        self.cx.inl_id += 1
        iid = self.cx.inl_id
        chain = None
        for c in reversed(cand):
            body = make(c, v)
            body = T(M.N_RETURN, -1, iid, [body], line) if ret else T(M.N_EXPR, 0, 0, [body], line) if expr else body
            cond = T(M.N_BIN, OPNUM['EQ'], 0, [T(M.N_LOCAL, 0, th, [], line), const(c, line)], line)
            chain = T(M.N_IF, 0, 0, [cond, body] + ([chain] if chain else []), line)
        if chain is not None:
            st.append(chain)
        if not expr:
            return T(M.N_BLOCK, 0, 0, st, line)
        U.nloc += 1
        return T(INLE, U.nloc - 1, iid, st, line)


# -------------------------------------------------------------------------------------------- value ranges
def join(a, b):
    if a is None: return b
    if b is None: return a
    return (min(a[0], b[0]), max(a[1], b[1]))


def fit(lo, hi):
    return (lo, hi) if I32_MIN <= lo and hi <= I32_MAX else FULL


def meet(a, b):
    lo, hi = max(a[0], b[0]), min(a[1], b[1])
    return (lo, hi) if lo <= hi else (lo, lo) if I32_MIN <= lo <= I32_MAX else a


class Ranges:
    """Flow-insensitive value ranges of globals and locals (fixpoint with widening), refined along the tree by
    conditions and canonical for loops. Proves array indices in range and operands non-negative."""
    ROUNDS = 8

    def __init__(self, sx, units, entries):
        self.sx, self.units = sx, units
        scr = sx.scr
        self.val = {('g', i): ((g['init'], g['init']) if 'decl' not in g else FULL) for i, g in enumerate(scr.globals)}
        for ui, u in enumerate(units):
            for i in range(u.nloc):
                self.val[('l', ui, i)] = (0, 0) if i >= u.npar else (FULL if ui in entries else None)
        self.uidx = {id(u): i for i, u in enumerate(units)}
        self.final = False
        rounds = 0
        while True:
            self.new = {}
            self.pass_()
            ch = False
            for v, r in self.new.items():
                j = join(self.val.get(v), r)
                if j != self.val.get(v):
                    self.val[v] = FULL if rounds >= self.ROUNDS else j
                    ch = True
            rounds += 1
            if not ch:
                break
        self.final = True
        self.pass_()

    def pass_(self):
        for ui, u in enumerate(self.units):
            self.u, self.ov = ui, {}
            self.stmt(u.body) if u.kind in ('fn', 'draw') else self.any(u.body)

    def get(self, v):
        return self.ov[v] if v in self.ov else self.val.get(v)

    def rec(self, v, r):
        self.ov.pop(v, None)
        if r is not None:
            self.new[v] = join(self.new.get(v), r)

    def var(self, n):
        if n.k == M.N_LOCAL: return ('l', self.u, n.val)
        if n.k == M.N_GLOBAL: return ('g', n.val)
        return None

    def assigned(self, n):
        vs, call = set(), False
        for m in walk(n):
            if m.k == M.N_SETL: vs.add(('l', self.u, m.val))
            elif m.k == M.N_SETG: vs.add(('g', m.val))
            elif m.k == INLE: vs.add(('l', self.u, m.aux))
            elif m.k == M.N_CALL: call = True
        return vs, call

    def forget(self, n):
        vs, call = self.assigned(n)
        for v in list(self.ov):
            if v in vs or (call and v[0] == 'g'):
                del self.ov[v]

    def refine(self, c, sense):
        if c.k == M.N_UN and c.aux == M.U_NOT:
            return self.refine(c.kids[0], not sense)
        if c.k == M.N_BIN and c.aux in (17, 18):
            if (c.aux == 17) == sense:
                self.refine(c.kids[0], sense)
                self.refine(c.kids[1], sense)
            return
        v = self.var(c)
        if v is not None:
            r = self.get(v)
            if r is not None:
                self.ov[v] = (0, 0) if not sense else (1, r[1]) if r[0] == 0 and r[1] >= 1 else r
            return
        if c.k != M.N_BIN or c.aux not in (11, 12, 13, 14, 15, 16):
            return
        op = OPNAME[c.aux]
        if not sense:
            op = {'EQ': 'NE', 'NE': 'EQ', 'LT': 'GE', 'GE': 'LT', 'LE': 'GT', 'GT': 'LE'}[op]
        a, b = c.kids
        ra, rb = self.quiet(a), self.quiet(b)
        if ra is None or rb is None:
            return
        for x, rx, ry, o in ((a, ra, rb, op), (b, rb, ra, {'LT': 'GT', 'GT': 'LT', 'LE': 'GE', 'GE': 'LE'}.get(op, op))):
            v = self.var(x)
            if v is None:
                continue
            if o == 'LT': r = (I32_MIN, ry[1] - 1)
            elif o == 'LE': r = (I32_MIN, ry[1])
            elif o == 'GT': r = (ry[0] + 1, I32_MAX)
            elif o == 'GE': r = (ry[0], I32_MAX)
            elif o == 'EQ': r = ry
            elif ry[0] == ry[1] == rx[0]: r = (rx[0] + 1, I32_MAX)
            elif ry[0] == ry[1] == rx[1]: r = (I32_MIN, rx[1] - 1)
            else: continue
            self.ov[v] = meet(rx, r)

    def quiet(self, n):  # a range without recording or annotating anything
        f, nw, ov = self.final, self.new, dict(self.ov)
        self.final, self.new = False, {}
        r = self.rng(n)
        self.final, self.new, self.ov = f, nw, ov
        return r

    def any(self, n):
        """Visit a node of any class (string expressions, references)."""
        if n.k in STRK:
            if n.k == M.N_SCOND:
                self.rng(n.kids[0])
                for c, s in ((n.kids[1], True), (n.kids[2], False)):
                    ov = dict(self.ov)
                    self.refine(n.kids[0], s)
                    self.any(c)
                    self.ov = ov
            else:
                for c in n.kids:
                    self.any(c)
        elif is_int(n):
            self.rng(n)

    def rng(self, n):
        k, kd = n.k, n.kids
        if k == M.N_CONST: return (n.val, n.val)
        if k in (M.N_LOCAL, M.N_GLOBAL): return self.get(self.var(n))
        if k == M.N_AGET:
            r = self.rng(kd[0])
            a = self.sx.scr.arrays[n.val]
            if self.final:
                n.safe = r is not None and r[0] >= 0 and r[1] < a['n']
            return (0, 255) if a['ty'] == 'byte' else FULL
        if k == M.N_PROP: return PROP_RANGE.get(n.aux, (-32768, 32767))
        if k == M.N_UN:
            r = self.rng(kd[0])
            if r is None: return None
            if n.aux == M.U_NEG: return fit(-r[1], -r[0])
            if n.aux == M.U_NOT: return (0, 1)
            if n.aux == M.U_BNOT: return (~r[1], ~r[0])
            if n.aux in (M.U_I2F, M.U_FIX): return fit(r[0] << 16, r[1] << 16)
            if n.aux == M.U_CAST: return r
            return (r[0] >> 16, r[1] >> 16)
        if k == M.N_COND:
            self.rng(kd[0])
            out = None
            for c, s in ((kd[1], True), (kd[2], False)):
                ov = dict(self.ov)
                self.refine(kd[0], s)
                r = self.rng(c)
                out = r if out is None else join(out, r) if r is not None else out
                self.ov = ov
            return out
        if k == M.N_BIN:
            a = self.rng(kd[0])
            if n.aux in (17, 18):
                ov = dict(self.ov)
                self.refine(kd[0], n.aux == 17)
                self.rng(kd[1])
                self.ov = ov
                return (0, 1)
            b = self.rng(kd[1])
            if a is None or b is None: return None
            op = OPNAME[n.aux]
            cb = b[0] if b[0] == b[1] else None
            if op == 'ADD': return fit(a[0] + b[0], a[1] + b[1])
            if op == 'SUB': return fit(a[0] - b[1], a[1] - b[0])
            if op in ('MUL', 'MULQ'):
                p = [a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1]]
                # both ranges known (not a half-open one a comparison left) and the product leaves int32, or a value
                # nothing bounds times a multiple of 1000 (seconds to ms wraps past 24.8 days; a hash constant is not one)
                known = all(abs(x) < 1 << 30 for x in a + b)
                ca = a[0] if a[0] == a[1] else None
                big = any(r == FULL and c is not None and c % 1000 == 0 and abs(c) >= 1000 for r, c in ((a, cb), (b, ca)))
                if self.final and op == 'MUL' and (big or known and not I32_MIN <= min(p) <= max(p) <= I32_MAX):
                    w = '%s: %s * %s can pass int32: the card wraps silently (clamp the value, use smaller units, or ' \
                        'muldiv())' % (at(n.line), *['%d' % r[0] if r[0] == r[1] else 'any int' if r == FULL else
                                                     '%d..%d' % r for r in (a, b)])
                    if w not in self.sx.cx.warn:
                        self.sx.cx.warn.append(w)
                return fit(min(p), max(p)) if op == 'MUL' else fit(min(p) >> 16, max(p) >> 16)
            if op == 'DIV':
                if cb is not None and cb > 0:
                    if self.final and a[0] >= 0 and cb & (cb - 1) == 0 and self.sx.cx.opt >= 1:
                        n.aux, kd[1] = OPNUM['SHR'], const(cb.bit_length() - 1)
                        self.sx.cx.stat['strength'] += 1
                    return (O.tdiv(a[0], cb), O.tdiv(a[1], cb))
                # a / b is monotone in a, and in b on each side of 0 (b = 0 faults: no value): the corners bound it.
                # An unbounded a stays unbounded (FULL: "nothing bounds it", which the int32 warning does not judge)
                if a == FULL: return FULL
                bs = [v for v in (b[0], -1, 1, b[1]) if v and b[0] <= v <= b[1]]
                q = [O.tdiv(x, y) for x in a for y in bs]
                return fit(min(q), max(q)) if q else FULL
            if op == 'MOD':
                m = max(abs(b[0]), abs(b[1]))
                if m == 0: return FULL
                if a[0] >= 0:
                    if self.final and cb is not None and cb > 0 and cb & (cb - 1) == 0 and self.sx.cx.opt >= 1:
                        n.aux, kd[1] = OPNUM['AND'], const(cb - 1)
                        self.sx.cx.stat['strength'] += 1
                    return (0, min(a[1], m - 1))
                return (-(m - 1), m - 1)
            if op == 'AND':
                if a[0] >= 0 and b[0] >= 0: return (0, min(a[1], b[1]))
                if b[0] >= 0: return (0, b[1])
                if a[0] >= 0: return (0, a[1])
                return FULL
            if op in ('OR', 'XOR'):
                return (0, (1 << max(a[1], b[1]).bit_length()) - 1) if a[0] >= 0 and b[0] >= 0 else FULL
            if op == 'SHL': return fit(a[0] << (cb & 31), a[1] << (cb & 31)) if cb is not None else FULL
            if op == 'SHR':
                if cb is not None: return (a[0] >> (cb & 31), a[1] >> (cb & 31))
                return (min(a[0], 0), max(a[1], 0))
            if op == 'DIVQ': return FULL
            return (0, 1)
        if k == M.N_CALL:
            cu = self.uidx[id(self.sx.fn[n.val])]
            for i, c in enumerate(kd):
                r = self.rng(c)
                if r is not None:
                    v = ('l', cu, i)
                    self.new[v] = join(self.new.get(v), r)
            for v in [v for v in self.ov if v[0] == 'g']:
                del self.ov[v]
            return FULL
        if k == INLE:
            res = ('l', self.u, n.aux)
            self.rec(res, (0, 0))
            for c in kd:
                self.stmt(c)
            return self.get(res)
        if k == M.N_STREQ:
            for c in kd:
                self.any(c)
            return (0, 1)
        if k in (M.N_HELPER, M.N_NATIVE):
            rs = []
            for c in kd:
                rs.append(self.rng(c) if is_int(c) else self.any(c))
            if k == M.N_NATIVE or any(r is None for c, r in zip(kd, rs) if is_int(c)):
                return FULL
            h = n.val
            if h == H['rand']: return (0, max(0, rs[0][1] - 1))
            if h == H['abs']: return FULL if rs[0][0] == I32_MIN else (0 if rs[0][0] <= 0 <= rs[0][1] else min(abs(rs[0][0]), abs(rs[0][1])), max(abs(rs[0][0]), abs(rs[0][1])))
            if h == H['min']: return (min(rs[0][0], rs[1][0]), min(rs[0][1], rs[1][1]))
            if h == H['max']: return (max(rs[0][0], rs[1][0]), max(rs[0][1], rs[1][1]))
            if h == H['clamp']: return (min(rs[1][0], rs[2][0]), max(rs[1][1], rs[2][1]))
            if h in (H['hit'], H['done']): return (0, 1)
            if h == H['now']: return (0, I32_MAX)
            if h in (H['@slen'], H['bytes']): return (0, M.MAX_STR)
            if h == H['text_width']: return (0, 6 * M.MAX_STR)
            if h == H['rgb'] or h == H['mix']: return (0, 0xFFFFFF)
            if h in (H['sin'], H['cos']): return (-65536, 65536)
            return FULL
        return FULL

    def exits(self, n):
        if n.k in (M.N_RETURN, M.N_BREAK, M.N_CONTINUE): return True
        if n.k == M.N_BLOCK: return bool(n.kids) and self.exits(n.kids[-1])
        if n.k == M.N_IF: return len(n.kids) == 3 and self.exits(n.kids[1]) and self.exits(n.kids[2])
        return False

    def stmt(self, n):
        k, kd = n.k, n.kids
        if k in (M.N_BLOCK, M.N_CASE):
            for c in kd:
                self.stmt(c)
        elif k == M.N_EXPR:
            self.any(kd[0])
        elif k in (M.N_SETL, M.N_SETG):
            v = ('l', self.u, n.val) if k == M.N_SETL else ('g', n.val)
            r = self.rng(kd[0])
            op = n.aux & 0x3F
            if op:
                r = self.quiet(T(M.N_BIN, op, 0, [T(M.N_LOCAL if k == M.N_SETL else M.N_GLOBAL, 0, n.val), kd[0]]))
            self.rec(v, r)
        elif k == M.N_SETA:
            r = self.rng(kd[0])
            self.rng(kd[1])
            if self.final:
                n.safe = r is not None and r[0] >= 0 and r[1] < self.sx.scr.arrays[n.val]['n']
        elif k == M.N_IF:
            self.rng(kd[0])
            saved = dict(self.ov)
            self.refine(kd[0], True)
            self.stmt(kd[1])
            self.ov = dict(saved)
            if len(kd) == 3:
                self.refine(kd[0], False)
                self.stmt(kd[2])
            self.ov = saved
            self.forget(n)
            if len(kd) == 2 and self.exits(kd[1]):
                self.refine(kd[0], False)
            elif len(kd) == 3 and self.exits(kd[2]) and not self.exits(kd[1]):
                self.refine(kd[0], True)
        elif k in (M.N_WHILE, M.N_DO):
            cond, body = (kd[0], kd[1]) if k == M.N_WHILE else (kd[1], kd[0])
            self.forget(n)
            saved = dict(self.ov)
            if k == M.N_WHILE:
                self.rng(cond)
                self.refine(cond, True)
            self.stmt(body)
            if k == M.N_DO:
                self.rng(cond)
            self.ov = saved
        elif k == M.N_FOR:
            self.stmt(kd[0])
            self.forget(n)
            saved = dict(self.ov)
            can = self.canonical(n)
            if can:
                v, body_r, all_r, trip = can
                self.rec(v, all_r)
                self.ov[v] = body_r
                self.rng(kd[1])
                self.stmt(kd[3])
                if self.final:
                    n.trip = trip
            else:
                self.rng(kd[1])
                self.refine(kd[1], True)
                self.stmt(kd[3])
                self.stmt(kd[2])
            self.ov = saved
        elif k == M.N_SWITCH:
            self.rng(kd[0])
            self.forget(n)
            for c in kd[1:]:
                ov = dict(self.ov)
                self.stmt(c)
                self.ov = ov
        elif k == M.N_RETURN:
            r = self.rng(kd[0]) if kd else (0, 0)
            if n.aux == -1:
                for m in self.inl_stack_res(n.val):
                    self.rec(m, r)
        elif k in (M.N_SETP, M.N_AFTER):
            self.rng(kd[0])
        elif k in (M.N_SETT, M.N_SETS):
            self.any(kd[0])

    def inl_stack_res(self, iid):
        # the result local of inline iid: found once per unit and cached
        key = (self.u, iid)
        c = self.__dict__.setdefault('_res', {})
        if key not in c:
            c[key] = [('l', self.u, m.aux) for m in walk(self.units[self.u].body) if m.k == INLE and m.val == iid][:1]
        return c[key]

    def canonical(self, n):
        """for (i = a; i < b; i += c) whose body does not assign i: (var, range in the body, range overall, trips)."""
        init, cond, step, body = n.kids
        if init.k == M.N_BLOCK and len(init.kids) == 1:
            init = init.kids[0]
        if step.k == M.N_BLOCK and len(step.kids) == 1:
            step = step.kids[0]
        if init.k != M.N_SETL or init.aux & 0x3F or cond.k != M.N_BIN or cond.aux not in (13, 14, 15, 16):
            return None
        i = init.val
        if cond.kids[0].k != M.N_LOCAL or cond.kids[0].val != i or step.k != M.N_SETL or step.val != i:
            return None
        sop, c = step.aux & 0x3F, step.kids[0]
        if sop not in (1, 2) or c.k != M.N_CONST or c.val == 0 or abs(c.val) > 65536:
            return None
        d = c.val if sop == 1 else -c.val
        v = ('l', self.u, i)
        if v in self.assigned(body)[0] or v in self.assigned(cond.kids[1])[0]:
            return None
        r0, rb = self.quiet(init.kids[0]), self.quiet(cond.kids[1])
        if r0 is None or rb is None:
            return None
        op = OPNAME[cond.aux]
        if d > 0 and op in ('LT', 'LE'):
            hi = rb[1] - (1 if op == 'LT' else 0)
            if hi + d > I32_MAX: return None
            body_r = (r0[0], max(hi, r0[0]))
            allr = (r0[0], max(r0[1], hi + d))
            trip = max(0, (hi - r0[0]) // d + 1)
        elif d < 0 and op in ('GT', 'GE'):
            lo = rb[0] + (1 if op == 'GT' else 0)
            if lo + d < I32_MIN: return None
            body_r = (min(lo, r0[1]), r0[1])
            allr = (min(r0[0], lo + d), r0[1])
            trip = max(0, (r0[1] - lo) // -d + 1)
        else:
            return None
        return v, body_r, allr, trip


# -------------------------------------------------------------------------------------------- lowering to IR
class Low:
    def __init__(self, sx, unit):
        self.sx, self.cx, self.u = sx, sx.cx, unit
        self.f = O.Fn(unit.name, unit.npar)
        self.loc = {i: i for i in range(unit.npar)}
        self.brk, self.cont, self.inl, self.loops = [], [], [], 0

    def L(self, i):
        if i not in self.loc:
            self.loc[i] = self.f.new()
        return self.loc[i]

    def c(self, v):
        t = self.f.new()
        self.f.emit('CONST', t, x=O.s32(v))
        return t

    def bin(self, op, a, b):
        t = self.f.new()
        name = OPNAME[op]
        if name in ('GT', 'GE'):
            self.f.emit('LT' if name == 'GT' else 'LE', t, b, a)
        else:
            self.f.emit(name, t, a, b)
        return t

    def sys(self, name, args=(), c=0, word=None, res=False):
        return self.f.call(('SYS', name, c, word, res), list(args), res)

    def unsupported(self, n, what):
        raise Unsupported('%s: %s is not supported by the script VM compiler' % (at(n.line), what))

    # ---- expressions
    def expr(self, n):
        f, k, kd, sx = self.f, n.k, n.kids, self.sx
        if k == M.N_CONST:  # a declared data handed on (a module's data parameter): its name's hash, as a native takes it
            return self.c(self.cx.sc.decls[n.val]['hash'] if n.aux == M.C_DECL else n.val)
        if k == M.N_SREF:  # the reference of a str parameter: every use was resolved at compile time (constprop)
            return self.c(n.val)
        if k == M.N_LOCAL:
            return self.L(n.val)
        if k == M.N_GLOBAL:
            t = f.new()
            f.emit('GLD', t, x=sx.gbase + n.val)
            return t
        if k == M.N_AGET:
            i = self.expr(kd[0])
            return self.aload(n, n.val, i)
        if k == M.N_PROP:
            t = f.new()
            f.emit('PGET', t, x=self.cx.cell_of(sx.scr.elems[n.val], n.aux))
            return t
        if k == M.N_BIN:
            if n.aux in (17, 18):
                t, done = f.new(), f.label()
                f.emit('CONST', t, x=int(n.aux == 18))
                self.branch(kd[0], done, n.aux == 18)
                v = self.expr(kd[1])
                z = self.c(0)
                f.emit('NE', t, v, z)
                f.emit('LABEL', x=done)
                return t
            a = self.expr(kd[0])
            return self.bin(n.aux, a, self.expr(kd[1]))
        if k == M.N_UN:
            a = self.expr(kd[0])
            if n.aux == M.U_CAST:
                return a
            t = f.new()
            if n.aux in (M.U_NEG, M.U_NOT, M.U_BNOT):
                f.emit({M.U_NEG: 'NEG', M.U_NOT: 'NOT', M.U_BNOT: 'BNOT'}[n.aux], t, a)
            else:
                f.emit('SHL' if n.aux in (M.U_I2F, M.U_FIX) else 'SHR', t, a, self.c(16))
            return t
        if k == M.N_COND:
            t, els, done = f.new(), f.label(), f.label()
            self.branch(kd[0], els, False)
            f.emit('MOV', t, self.expr(kd[1]))
            f.emit('JMP', x=done)
            f.emit('LABEL', x=els)
            f.emit('MOV', t, self.expr(kd[2]))
            f.emit('LABEL', x=done)
            return t
        if k == M.N_CALL:
            args = [self.expr(c) for c in kd]
            return f.call(('CALL', sx.fn[n.val].vm), args, True)
        if k == INLE:
            res, end = self.L(n.aux), f.label()
            f.emit('CONST', res, x=0)
            self.inl.append((n.val, end, res))
            saved = self.brk, self.cont
            self.brk, self.cont = [], []
            for c in kd:
                self.stmt(c)
            self.brk, self.cont = saved
            self.inl.pop()
            f.emit('LABEL', x=end)
            return res
        if k == M.N_STREQ:
            self.sys('S_OPEN')
            self.str(kd[0])
            self.sys('S_OPEN')
            self.str(kd[1])
            r = self.sys('S_EQ', res=True)
            if n.aux:
                t = f.new()
                f.emit('NOT', t, r)
                return t
            return r
        if k == M.N_HELPER:
            return self.helper(n)
        if k == M.N_NATIVE:
            # a declared data argument (script.py Q) is its name's FNV-1a hash on the card (ADR-0156 section 1)
            kd = [const(self.cx.sc.decls[c.val]['hash'], c.line) if c.k == M.N_CONST and c.aux == M.C_DECL else c
                  for c in kd]
            ints = [self.expr(c) for c in kd if is_int(c)]
            strs = [c for c in kd if c.k in STRK]
            if len(strs) > 1 or len(ints) > 4 or any(c.k >= 56 for c in kd):
                self.unsupported(n, 'this native call signature')
            if strs:
                self.sys('S_OPEN')
                self.str(strs[0])
            return self.sys('NATIVE', ints, c=len(ints), word=n.val | (len(strs) << 16), res=True)
        self.unsupported(n, 'node kind %s' % M.KIND_NAME.get(k, k))

    def aload(self, n, arr, i):
        a = self.sx.scr.arrays[arr]
        if not n.safe or self.cx.opt == 0:
            self.f.emit('CHK', a=i, x=self.sx.abase + arr)
            self.cx.stat['chk'] += 1
        else:
            self.cx.stat['chk_proved'] += 1
        t = self.f.new()
        self.f.emit('ALD', t, i, x=(self.sx.abase + arr, a['ty'] == 'byte'))
        return t

    def branch(self, n, label, sense):
        """Jump to label when truth(n) == sense."""
        f = self.f
        if n.k == M.N_CONST:
            if bool(n.val) == sense:
                f.emit('JMP', x=label)
        elif n.k == M.N_UN and n.aux == M.U_NOT:
            self.branch(n.kids[0], label, not sense)
        elif n.k == M.N_BIN and n.aux in (17, 18):
            if (n.aux == 18) == sense:  # either side decides
                self.branch(n.kids[0], label, sense)
                self.branch(n.kids[1], label, sense)
            else:
                skip = f.label()
                self.branch(n.kids[0], skip, not sense)
                self.branch(n.kids[1], label, sense)
                f.emit('LABEL', x=skip)
        else:
            f.emit('JNZ' if sense else 'JZ', a=self.expr(n), x=label)

    def helper(self, n):
        f, kd, sx, h = self.f, n.kids, self.sx, n.val
        name = HNAME.get(h, '?')
        v = [self.expr(c) if is_int(c) else None for c in kd]
        if name in ('clear', 'fill', 'pixel'):
            sx.uses |= DRAW_BUF
            return self.sys('D_' + name.upper(), v)
        if name == 'sprite':
            sx.uses |= DRAW_SPR
            return self.sys('D_SPRITE', v)
        if name == 'tiles':
            sx.uses |= DRAW_TILE
            cols, rows = kd[1], kd[2]
            a = sx.scr.arrays[kd[0].val]
            if cols.k != M.N_CONST or rows.k != M.N_CONST or a['ty'] != 'byte':
                self.unsupported(n, 'tiles() whose columns / rows are not compile-time constants')
            if cols.val < 0 or rows.val < 0 or cols.val * rows.val > a['n']:
                raise Unsupported('%s: tiles(): %d x %d cells but the array has %d' % (at(n.line), cols.val, rows.val, a['n']))
            sx.tiles.append((sx.abase + kd[0].val, cols.val, rows.val))
            return self.sys('D_TILES', v[3:5], c=len(sx.tiles) - 1)
        if name == 'text':
            sx.uses |= DRAW_TXT
            for m in walk(kd[2]):  # the canvas font is the built-in 5x7: ASCII only (a <text> element takes any font)
                lit = bytes(sx.scr.strings[m.val:m.val + m.aux]) if m.k == M.N_STR else b''
                if any(b > 126 for b in lit):
                    raise Unsupported("%s: text() draws with the canvas font, 5x7 ASCII: \"%s\" has letters outside it "
                                      "(the card would show '?'); put this text in a <text> element"
                                      % (at(m.line), lit.decode('utf-8', 'replace')))
            self.sys('S_OPEN')
            self.str(kd[2])
            return self.sys('D_TEXT', [v[0], v[1], v[3]])
        if name in ('anim', 'tween', 'stop', 'done'):
            if kd[0].k != M.N_PREF:
                self.unsupported(n, '%s() of an element handle' % name)
            tw = self.cx.tween_of(sx.scr.elems[kd[0].val], kd[0].aux)
            if name in ('anim', 'tween'):
                return self.sys('ANIM', v[1:5], word=tw)
            return self.sys('STOP' if name == 'stop' else 'DONE', word=tw, res=name == 'done')
        if name == 'rand':
            t = f.new()
            f.emit('RAND', t, v[0])
            return t
        if name == 'abs':
            t = f.new()
            f.emit('ABS', t, v[0])
            return t
        if name in ('min', 'max'):
            t = f.new()
            f.emit(name.upper(), t, v[0], v[1])
            return t
        if name == 'clamp':
            if kd[1].k == M.N_CONST and kd[2].k == M.N_CONST and kd[1].val <= kd[2].val:
                t, t2 = f.new(), f.new()
                f.emit('MAX', t, v[0], v[1])
                f.emit('MIN', t2, t, v[2])
                return t2
            return self.sys('CLAMP', v, res=True)
        if name in ('muldiv', 'hit', 'lerp', 'mix', 'sin', 'cos', 'rgb', 'now'):
            return self.sys(name.upper(), v, res=True)
        if name == 'seed':
            return self.sys('SEED', v)
        if name == 'go':
            return self.sys('GO', v)
        if name == 'stale':  # the argument names a declared data: a constant decl index
            if kd[0].k != M.N_CONST:
                self.unsupported(n, 'stale() of a data parameter that is not known at compile time')
            return self.sys('STALE', word=kd[0].val, res=True)
        if name in ('num', '@slen', 'bytes', 'text_width'):
            self.sys('S_OPEN')
            self.str(kd[0])
            return self.sys({'num': 'S_NUM', '@slen': 'S_SLEN', 'bytes': 'S_BYTES', 'text_width': 'S_TWIDTH'}[name], res=True)
        if name == 'emit':
            self.sys('S_OPEN')
            self.str(kd[0])
            return self.sys('S_EMIT', [v[1]])
        if name == 'setall':
            if kd[0].k != M.N_AREF:
                self.unsupported(n, 'setall() of an array parameter')
            a = sx.scr.arrays[kd[0].val]
            x = v[1]
            if a['ty'] == 'fix':
                x = f.new()
                f.emit('SHL', x, v[1], self.c(16))
            return self.sys('SETALL', [x], c=sx.abase + kd[0].val)
        self.unsupported(n, 'helper %s()' % name)

    # ---- strings: appended to the innermost open buffer
    def str(self, n):
        k, kd, sx = n.k, n.kids, self.sx
        if k == M.N_STR:
            if n.aux > 255:
                self.unsupported(n, 'a string literal longer than 255 bytes')
            if n.aux:
                self.sys('S_LIT', c=n.aux, word=sx.strbase + n.val)
        elif k == M.N_SVAR:
            self.sys('S_VAR', word=sx.sbase + n.val)
        elif k == M.N_SDATA:
            self.sys('S_FIELD', word=n.val)
        elif k == M.N_CAT:
            for j, c in enumerate(kd):
                if c.k in STRK:
                    self.str(c)
                else:
                    self.sys('S_FIX' if n.aux & (1 << j) else 'S_INT', [self.expr(c)])
        elif k == M.N_SCOND:
            els, done = self.f.label(), self.f.label()
            self.branch(kd[0], els, False)
            self.str(kd[1])
            self.f.emit('JMP', x=done)
            self.f.emit('LABEL', x=els)
            self.str(kd[2])
            self.f.emit('LABEL', x=done)
        elif k == M.N_HELPERT:
            name = HNAME.get(n.val, '?')
            v = [self.expr(c) if is_int(c) else None for c in kd]
            if name in ('str', 'vnd'):
                self.sys('S_INT' if name == 'str' else 'S_VND', v)
            elif name in ('pad', 'fixed'):
                self.sys('S_PAD' if name == 'pad' else 'S_FIXED', v)
            elif name in ('upper', 'lower'):
                m = self.sys('S_MARK', res=True)
                self.str(kd[0])
                self.sys('S_CASE', [m], c=int(name == 'upper'))
            elif name == 'sub':
                m = self.sys('S_MARK', res=True)
                self.str(kd[0])
                self.sys('S_SUB', [m, v[1], v[2]])
            else:
                self.unsupported(n, 'string helper %s()' % name)
        else:
            self.unsupported(n, 'string node %s' % M.KIND_NAME.get(k, k))

    # ---- statements
    def loop(self, body, cond, step=None, do=False):
        f = self.f
        lb, lc, lcond, le = f.label(), f.label(), f.label(), f.label()
        lid = self.cx.loop_id = self.cx.loop_id + 1
        f.emit('PRE', x=lid)
        if not do:
            f.emit('JMP', x=lcond)
        f.emit('LABEL', x=lb)
        self.brk.append(le)
        self.cont.append(lc)
        self.stmt(body)
        self.brk.pop()
        self.cont.pop()
        f.emit('LABEL', x=lc)
        if step is not None:
            self.stmt(step)
        f.emit('LABEL', x=lcond)
        self.branch(cond, lb, True)  # the backward jump: one step of budget per iteration
        f.emit('LABEL', x=le)
        f.emit('LEND', x=lid)

    def stmt(self, n):
        f, k, kd, sx = self.f, n.k, n.kids, self.sx
        op = n.aux & 0x3F if k in (M.N_SETL, M.N_SETG, M.N_SETA, M.N_SETP, M.N_SETS) else 0
        if k in (M.N_BLOCK, M.N_CASE):
            for c in kd:
                self.stmt(c)
        elif k == M.N_EXPR:
            if kd[0].k in STRK:
                self.unsupported(n, 'a string expression statement')
            self.expr(kd[0])
        elif k == M.N_SETL:
            v = self.expr(kd[0])
            d = self.L(n.val)
            f.emit('MOV', d, self.bin(op, d, v) if op else v)
        elif k == M.N_SETG:
            g = sx.gbase + n.val
            v = self.expr(kd[0])
            if op:
                t = f.new()
                f.emit('GLD', t, x=g)
                v = self.bin(op, t, v)
            f.emit('GSTD' if g in self.cx.tracked else 'GST', a=v, x=g)
        elif k == M.N_SETA:
            a = sx.scr.arrays[n.val]
            arr = sx.abase + n.val
            i = self.expr(kd[0])
            v = self.expr(kd[1])
            if op:
                v = self.bin(op, self.aload(n, n.val, i), v)
            elif not n.safe or self.cx.opt == 0:
                f.emit('CHK', a=i, x=arr)
                self.cx.stat['chk'] += 1
            else:
                self.cx.stat['chk_proved'] += 1
            f.emit('AST', a=v, b=i, x=(arr, a['ty'] == 'byte', ('a', arr) in self.cx.tracked))
        elif k == M.N_SETP:
            cell = self.cx.cell_of(sx.scr.elems[n.val & 0xFFFF], n.val >> 16)
            v = self.expr(kd[0])
            if op:
                t = f.new()
                f.emit('PGET', t, x=cell)
                v = self.bin(op, t, v)
            f.emit('PSET', a=v, x=cell)
        elif k == M.N_SETT:
            self.sys('S_OPEN')
            self.str(kd[0])
            self.sys('S_TEXT', word=self.cx.text_of(sx.scr.elems[n.val]))
        elif k == M.N_SETS:
            self.sys('S_OPEN')
            if op:
                self.sys('S_VAR', word=sx.sbase + n.val)
            self.str(kd[0])
            self.sys('S_SET', word=sx.sbase + n.val)
        elif k == M.N_IF:
            els, done = f.label(), f.label()
            self.branch(kd[0], els, False)
            self.stmt(kd[1])
            if len(kd) == 3:
                f.emit('JMP', x=done)
            f.emit('LABEL', x=els)
            if len(kd) == 3:
                self.stmt(kd[2])
            f.emit('LABEL', x=done)
        elif k == M.N_WHILE:
            self.loop(kd[1], kd[0])
        elif k == M.N_DO:
            self.loop(kd[0], kd[1], do=True)
        elif k == M.N_FOR:
            self.stmt(kd[0])
            self.loop(kd[3], kd[1], kd[2])
        elif k == M.N_SWITCH:
            v = self.expr(kd[0])
            end = f.label()
            labs = [f.label() for _ in kd[1:]]
            dflt = None
            for c, lb in zip(kd[1:], labs):
                if c.aux:
                    dflt = lb if dflt is None else dflt
                else:
                    t = f.new()
                    f.emit('EQ', t, v, self.c(c.val))
                    f.emit('JNZ', a=t, x=lb)
            f.emit('JMP', x=end if dflt is None else dflt)
            self.brk.append(end)
            for c, lb in zip(kd[1:], labs):
                f.emit('LABEL', x=lb)
                self.stmt(c)
            self.brk.pop()
            f.emit('LABEL', x=end)
        elif k == M.N_BREAK:
            f.emit('JMP', x=self.brk[-1])
        elif k == M.N_CONTINUE:
            f.emit('JMP', x=self.cont[-1])
        elif k == M.N_RETURN:
            if n.aux == -1:
                fr = next(x for x in reversed(self.inl) if x[0] == n.val)
                f.emit('MOV', fr[2], self.expr(kd[0])) if kd else f.emit('CONST', fr[2], x=0)
                f.emit('JMP', x=fr[1])
            elif self.u.ret == 'void' and not kd:
                f.emit('RET0')
            else:
                f.emit('RET', a=self.expr(kd[0]) if kd else self.c(0))
        elif k == M.N_AFTER:
            self.sys('AFTER', [self.expr(kd[0])], word=sx.fn[n.val].vm)
        elif k != M.N_NOP:
            self.unsupported(n, 'statement kind %s' % M.KIND_NAME.get(k, k))

    def run(self):
        u, f, sx = self.u, self.f, self.sx
        for i in range(u.npar, u.nloc):  # locals start at 0 (rt_script.c call()); dead ones are removed
            f.emit('CONST', self.L(i), x=0)
        if u.kind == 'text':
            self.sys('S_OPEN')
            self.str(u.body)
            self.sys('S_TEXT', word=u.target)
            f.emit('RET0')
        elif u.kind == 'prop':
            f.emit('PSET', a=self.expr(u.body), x=u.target)
            f.emit('RET0')
        else:
            self.stmt(u.body)
            f.emit('RET0') if u.ret == 'void' else f.emit('RET', a=self.c(0))
        return f


# -------------------------------------------------------------------------------------------- whole program
class Compiler:
    def __init__(self, lay, sc, sbytes, ebytes, sheets, opt=2, inline=True, inline_max=40):
        self.lay, self.sc, self.opt, self.inline, self.inline_max = lay, sc, opt, inline and opt >= 1, inline_max
        self.sheets = sheets
        self.el = {e['uid']: e for e in lay.els}
        self.cells, self.cell_ix, self.tweens, self.texts, self.text_ix = [], {}, [], [], {}
        self.inl_id = self.loop_id = 0
        self.stat = dict(chk=0, chk_proved=0, const_globals=0, folded_helpers=0, folded_calls=0, strength=0, inlined=0,
                         hoisted=0, tree_nodes=0, tree_bytes=0, s_bytes=len(sbytes), e_bytes=len(ebytes))
        self.stat['tree_nodes'] = sum(sum(1 for _ in self.nwalk(f['body'])) for s in sc.scripts for f in s.funcs) + \
            sum(sum(1 for _ in self.nwalk(b['node'])) for b in sc.binds if not isinstance(b['node'], int))
        self.stat['tree_bytes'] = 12 * self.stat['tree_nodes']

    @staticmethod
    def nwalk(n):
        yield n
        for c in n.kids:
            yield from Compiler.nwalk(c)

    # ---- element properties and texts
    def prop_init(self, uid, prop):
        e = self.el[uid]
        name = M.PROPS[prop]
        v = {'x': e['x'], 'y': e['y'], 'w': e['w'], 'h': e['h'], 'z': e['z'], 'src_x': e.get('sx', 0),
             'src_y': e.get('sy', 0), 'alpha': e['alpha'], 'color': e['color'], 'visible': 0 if e.get('hidden') else 1}.get(name, 0)
        return clampv(prop, v)

    def cell_of(self, uid, prop, create=True):
        key = (uid, prop)
        if key not in self.cell_ix:
            if not create or self.frozen:
                if create:
                    raise Unsupported('internal: property cell created late')
                return None
            self.cell_ix[key] = len(self.cells)
            self.cells.append(key)
        return self.cell_ix[key]

    def tween_of(self, uid, prop):
        c = self.cell_of(uid, prop)
        if c not in self.tweens:
            self.tweens.append(c)
        return self.tweens.index(c)

    def text_of(self, uid):
        if uid not in self.text_ix:
            if self.el[uid]['kind'] != M.K_TEXT:
                raise Unsupported('element %s: text set on a non-text element' % self.el[uid]['id'])
            self.text_ix[uid] = len(self.texts)
            self.texts.append(uid)
        return self.text_ix[uid]

    def compile(self):
        sc = self.sc
        self.frozen = False
        del LOC[1:]
        LOC[0] = getattr(self, 'src', '')  # the scene file (cells.py names it): errors read file:line
        S = [Script(self, s) for s in sc.scripts]
        gb = ab = sb = stb = 0
        strtab = bytearray()
        for sx in S:
            sx.gbase, sx.abase, sx.sbase, sx.strbase = gb, ab, sb, len(strtab)
            gb += len(sx.scr.globals)
            ab += len(sx.scr.arrays)
            sb += len(sx.scr.strvars)
            strtab += bytes(sx.scr.strings)
            sx.extra = []
        NG, NA, NS, NF = gb, ab, sb, len(sc.fields)
        if NA > 255:
            raise Unsupported('more than 255 arrays')
        # property cells: every (element, property) a script writes, animates or binds; the others are constants
        for sx in S:
            sx.handles()
            for u in sx.fn:
                for n in walk(u.body):
                    if n.k in (M.N_ESETP, M.N_EPREF):  # a handle: a cell of every element it can be
                        for c in n.cand:
                            self.cell_of(sx.scr.elems[c], n.val if n.k == M.N_ESETP else n.aux)
                    if n.k == M.N_SETP:
                        self.cell_of(sx.scr.elems[n.val & 0xFFFF], n.val >> 16)
                    elif n.k == M.N_PREF:
                        self.cell_of(sx.scr.elems[n.val], n.aux)
        for b in sc.binds:
            if b['prop'] not in (M.B_TEXT, M.B_DRAW):
                self.cell_of(b['uid'], b['prop'])
        self.frozen = True
        # dependency sets -> which stores track changes
        def dep(sx, d):
            ng, na = len(sx.scr.globals), len(sx.scr.arrays)
            if d == M.DEP_FRAME: return NONE
            if d & M.DEP_FIELD: return NG + NA + NS + (d & 0x7FFF)
            if d < ng: return sx.gbase + d
            if d < ng + na: return NG + sx.abase + d - ng
            return NG + NA + sx.sbase + d - ng - na
        self.tracked = set()
        bdeps = []
        for b in sc.binds:
            ds = [dep(S[b['script']], d) for d in sorted(b['deps'])]
            bdeps.append(ds)
            for d in ds:
                if d < NG: self.tracked.add(d)
                elif d < NG + NA: self.tracked.add(('a', d - NG))
        # units: functions, then one per binding
        bunits = []
        for bi, b in enumerate(sc.binds):
            sx = S[b['script']]
            if b['prop'] == M.B_DRAW:
                bunits.append(None)
                continue
            u = Unit('bind%d' % bi, 0, 0, conv(b['node']), kind='text' if b['prop'] == M.B_TEXT else 'prop')
            u.target = self.text_of(b['uid']) if b['prop'] == M.B_TEXT else self.cell_of(b['uid'], b['prop'])
            sx.extra.append(u)
            bunits.append(u)
        funcs, vm_units = [], []
        for sx in S:
            scr = sx.scr
            for u in sx.fn + sx.extra:
                u.body = sx.fold(u.body)
            names = {k: scr.names[k][1] for k in ('init', 'update', 'draw') if scr.names.get(k, ('',))[0] == 'f'}
            entries = set(names.values()) | {e['fn'] for e in sc.events if e['script'] == sx.idx and not e['act']}
            draw = names.get('draw')
            # functions whose result is used as a drawing colour are always inlined (their returns become indices)
            force = set()

            # (and those a drawn colour passes through as a parameter, a variable or an array element)
            seen = set()

            def colcalls(n, fi, sx=sx, force=force, seen=seen):
                if n.k == M.N_CALL:
                    force.add(n.val)
                    if ('r', n.val) not in seen:
                        seen.add(('r', n.val))
                        for m in walk(sx.fn[n.val].body):
                            if m.k == M.N_RETURN and m.kids:
                                colcalls(m.kids[0], n.val)
                elif n.k == M.N_COND:
                    colcalls(n.kids[1], fi)
                    colcalls(n.kids[2], fi)
                elif n.k in (M.N_LOCAL, M.N_GLOBAL, M.N_AGET):
                    key = ('l', fi, n.val) if n.k == M.N_LOCAL else ('g' if n.k == M.N_GLOBAL else 'a', n.val)
                    if key in seen:
                        return
                    seen.add(key)
                    for fj, w in enumerate(sx.fn):
                        for m in walk(w.body):
                            if m.k == M.N_SETL and key == ('l', fj, m.val) or m.k == M.N_SETG and key == ('g', m.val):
                                colcalls(m.kids[0], fj)
                            elif m.k == M.N_SETA and key == ('a', m.val):
                                colcalls(m.kids[1], fj)
                            elif m.k == M.N_CALL and key[0] == 'l' and m.val == fi and n.val < len(m.kids):
                                force.add(fi)
                                colcalls(m.kids[n.val], fj)
            for fi, u in enumerate(sx.fn):
                for n in walk(u.body):
                    if n.k == M.N_HELPER and HNAME.get(n.val) in ('clear', 'fill', 'pixel'):
                        colcalls(n.kids[-1], fi)
            force |= {i for i, f in enumerate(scr.funcs) if f.get('draws') and i != draw}  # one draw function
            # a str / array / data parameter is a reference fixed at each call: such a function is always inlined
            # (a data parameter: stale(d) then names a constant decl)
            force |= {i for i, f in enumerate(scr.funcs)
                      if any(p[1] in ('str', 'data') or p[1].startswith('a:') for p in f['params'])}
            live = sx.plan_inline(entries, force)
            self.stat['inlined'] += sx.ninl
            units = [sx.fn[i] for i in live] + sx.extra
            for u in units:
                u.body = sx.fold(u.body)
                sx.dehandled = False
                u.body = sx.dehandle(u.body, u)
                if sx.dehandled:
                    u.body = sx.fold(u.body)
            # drawing: only draw() (and what it calls) may draw; colours of the buffer become palette indices
            for fi in live:
                u = sx.fn[fi]
                for n in walk(u.body):
                    if n.k == M.N_HELPER and M.HELPERS.get(HNAME.get(n.val), (0, '', '', 0))[3]:
                        if scr.canvas is None:
                            raise Unsupported('%s: drawing without a canvas' % at(n.line))
                        name = HNAME[n.val]
                        if name in ('clear', 'fill', 'pixel'):
                            n.kids[-1] = sx.colidx(n.kids[-1], name + '()', u)
                        elif name not in ('sprite', 'tiles', 'text'):
                            raise Unsupported('%s: %s(): batch drawing is not lowered yet' % (at(n.line), name))
                        if fi != draw:
                            raise Unsupported('%s: %s() outside draw() (function %s): the retained layers are '
                                              'rebuilt by draw() only' % (at(n.line), name, u.name))
            sx.colvars(units)
            ent_units = {i for i, u in enumerate(units) if u.kind != 'fn' or sx.fn.index(u) in entries}
            for i, u in enumerate(units):
                if u.kind == 'fn' and sx.fn.index(u) == draw:
                    u.kind = 'draw'
            Ranges(sx, units, ent_units)
            for u in units:
                u.vm = len(vm_units)
                vm_units.append((sx, u))
            sx.entries, sx.names_fn, sx.units = entries, names, units
        # code
        writes = {}
        for sx, u in vm_units:
            if u.kind in ('fn', 'draw'):
                fi = sx.fn.index(u)
                writes[u.vm] = {sx.gbase + w[1] for w in sx.scr.funcs[fi]['writes'] if w[0] == 'g'}
        for sx, u in vm_units:
            f = Low(sx, u).run()
            O.optimise(f, writes, self.opt)
            self.stat['hoisted'] += getattr(f, 'hoisted', 0)
            O.regalloc(f)
            funcs.append(f)
        words, offs = O.assemble(funcs)
        # call depth and register stack
        callees = [sorted({i[4][0] for i in f.code if i[0] == 'CALL'}) for f in funcs]
        memo = {}

        def need(fi):
            if fi not in memo:
                f = funcs[fi]
                memo[fi] = (max([f.frame + f.maxargs] + [f.frame + need(c)[0] for c in callees[fi]]),
                            max([0] + [1 + need(c)[1] for c in callees[fi]]))
            return memo[fi]
        reg_words = max([1] + [need(i)[0] for i in range(len(funcs))])
        call_depth = max([1] + [need(i)[1] for i in range(len(funcs))])
        if call_depth > 32:  # dp_vm.c CK_DEPTH (script.py MAX_CALLS refuses it first; inlining only lowers it)
            deep = max(range(len(funcs)), key=lambda i: need(i)[1])
            sx, u = vm_units[deep]
            raise Unsupported('%s: function %s: calls nest %d deep, the card follows 32'
                              % (at(next((n.line for n in walk(u.body) if n.line), 0)), u.name, call_depth))
        self.S, self.funcs, self.words, self.offs = S, funcs, words, offs
        self.dims = dict(NG=NG, NA=NA, NS=NS, NF=NF, reg_words=reg_words, call_depth=call_depth)
        self.bdeps, self.bunits, self.strtab = bdeps, bunits, bytes(strtab)
        self.vm_units = vm_units
        # drawing pools per canvas script
        for sx in S:
            sx.spr_n = sx.txt_n = sx.txt_cap = 0
            d = sx.names_fn.get('draw')
            if d is not None and sx.uses:
                body = sx.fn[d].body
                sx.spr_n = self.bound(body, 'sprite')
                sx.txt_n = self.bound(body, 'text')
                sx.txt_cap = max([self.strmax(n.kids[2]) for n in walk(body) if n.k == M.N_HELPER and
                                  HNAME.get(n.val) == 'text'] + [0])
                self.order_check(sx, body)
        return self

    def bound(self, n, name):
        """Upper bound of the number of name() calls in one run of tree n (a loop that is not a constant for: error)."""
        k = n.k
        if k == M.N_HELPER and HNAME.get(n.val) == name:
            return 1
        if k == M.N_IF:
            return self.bound(n.kids[0], name) + max(self.bound(c, name) for c in n.kids[1:])
        if k in (M.N_WHILE, M.N_DO, M.N_FOR):
            inner = sum(self.bound(c, name) for c in n.kids)
            if not inner:
                return 0
            if k == M.N_FOR and n.trip is not None:
                return n.trip * inner  # too many for the slots: cells.py names the number
            raise Unsupported('%s: %s() in a loop whose number of turns is not a constant: its pool of layers '
                              'cannot be sized (a for loop with constant bounds can)' % (at(n.line), name))
        return sum(self.bound(c, name) for c in n.kids)

    def strmax(self, n):
        if n.k == M.N_STR: return n.aux
        if n.k == M.N_CAT: return min(M.MAX_STR, sum(self.strmax(c) if c.k in STRK else 11 for c in n.kids))
        if n.k == M.N_SCOND: return max(self.strmax(n.kids[1]), self.strmax(n.kids[2]))
        return M.MAX_STR

    def order_check(self, sx, body):
        """The retained layers are stacked tiles < buffer < sprites < text: a draw() that paints in another order
        (a fill after a sprite it could cover) would look different, so it is refused."""
        # ponytail: order by kind only (no overlap test); splitting the buffer into several layers would lift it
        rank = {'tiles': 0, 'clear': 1, 'fill': 1, 'pixel': 1, 'sprite': 2, 'text': 3}
        seq = []

        def go(n, rep):
            if n.k == M.N_HELPER and HNAME.get(n.val) in rank:
                seq.append((rank[HNAME[n.val]], n.line, HNAME[n.val]))
            if n.k in (M.N_WHILE, M.N_DO, M.N_FOR):
                for _ in range(2):
                    for c in n.kids:
                        go(c, rep)
            else:
                for c in n.kids:
                    go(c, rep)
        go(body, 1)
        top = (-1, 0, '')
        for r in seq:
            if r[0] < top[0]:
                raise Unsupported('%s: %s() after %s() (%s) in draw(): the layers are stacked tiles, drawing '
                                  'buffer, sprites, text; draw in that order' % (at(r[1]), r[2], top[2], at(top[1])))
            top = max(top, r)
        if sx.uses & DRAW_TILE and len(sx.tiles) > 1:
            self.warn.append('%d tiles() layers in draw order' % len(sx.tiles))

    warn = []


def ram_bytes(d):
    """RAM block of dpvm_open (mirrors dp_vm.c)."""
    def a8(x): return (x + 7) & ~7
    def a4(x): return (x + 3) & ~3
    off = 1024
    for n in (d['n_globals'] * 4, d['n_cells'] * 4, d['reg_words'] * 4, ((d['n_dirty'] + 31) // 32) * 4,
              (d['n_events'] + d['n_arrays']) * 4, d['n_arrays'] * 8, d['n_tweens'] * 20, d['n_after'] * 8,
              d['n_scripts'] * 16, d['call_depth'] * 8, d['n_canvas'] * 8, d['n_events'], d['n_tiles'], 4 * 100,
              d.get('n_decls', 0) * 4, ((d.get('n_decls', 0) + 31) // 32) * 4):
        off += a8(n)
    for ln, by, slot in d['arrays']:
        if slot == 0xFF:
            off += a8(ln * (1 if by else 4))
    for n in d['canvbuf']:
        off += a8(n)
    for cap in d['strs']:
        off += a4(cap + 2)
    off = a8(off)
    for cap in d['fields']:
        off += a4(cap + 2)
    return a8(off)


def write_dpv(cx, plan, pdp_crc):
    """The .dpv image (dp_vm_internal.h)."""
    sc, S, D = cx.sc, cx.S, cx.dims
    NG, NA, NS, NF = D['NG'], D['NA'], D['NS'], D['NF']
    blob = bytearray(144)
    off = {}

    def put(name, data):
        while len(blob) % 4:
            blob.append(0)
        off[name] = len(blob)
        blob.extend(data)
        return off[name]

    def data(b):  # initial values: offset of bytes placed in the image
        while len(blob) % 4:
            blob.append(0)
        o = len(blob)
        blob.extend(b)
        return o
    aft0 = 0
    scripts = bytearray()
    canvases = bytearray()
    ncanvas = 0
    for sx in S:
        scr = sx.scr
        fn = sx.names_fn
        ci = NONE
        if scr.canvas is not None:
            ci = ncanvas
            ncanvas += 1
            c = plan['canvas'][sx.idx]
            canvases += struct.pack('<BBBB12H', c['buf_slot'], c['tw'], c['th'], 0, c['w'], c['h'], c['ink_slot'], c['spr_slot0'],
                                    c['spr_n'], c['spr_frames'], c['txt_tslot0'], c['txt_vslot0'], c['txt_n'], c['tile0'],
                                    c['tile_n'], c['txt_cap'])
        upd = fn.get('update')
        scripts += struct.pack('<IIHHBBHHH', scr.budget, scr.seed or 0,
                               sx.fn[fn['init']].vm if 'init' in fn else NONE, sx.fn[upd].vm if upd is not None else NONE,
                               sx.fn[upd].npar if upd is not None else 0, scr.n_after, aft0, ci, 0)
        aft0 += scr.n_after
    put('scripts', scripts)
    put('funcs', struct.pack('<%dI' % len(cx.offs), *cx.offs))
    put('code', struct.pack('<%dI' % len(cx.words), *cx.words))
    put('ginit', b''.join(struct.pack('<i', sx.ginit.get(i, g['init'])) for sx in S for i, g in enumerate(sx.scr.globals)))
    arrays, arr_dims = bytearray(), []
    ai = 0
    for sx in S:
        for li, a in enumerate(sx.scr.arrays):
            by = a['ty'] == 'byte'
            io = 0
            if li in sx.ainit:  # a colour array drawn into the canvas: palette indices
                io = data(sx.ainit[li])
            elif a.get('init') is not None:  # script.py: the offset of the initial values in the script's data pool (0 is a valid offset)
                io = data(bytes(sx.scr.data[a['init']:a['init'] + a['n'] * (1 if by else 4)]))
            slot, ver = plan['array'].get(ai, (0xFF, NONE))
            arrays += struct.pack('<HBBHHI', a['n'], int(by), slot, NG + ai if (('a', ai) in cx.tracked or ver != NONE) else NONE, ver, io)
            arr_dims.append((a['n'], by, slot))
            ai += 1
    put('arrays', arrays)
    strs, str_caps = bytearray(), []
    si = 0
    for sx in S:
        for v in sx.scr.strvars:
            init = v.get('init') or b''
            init = init.encode() if isinstance(init, str) else bytes(init)
            strs += struct.pack('<BBHI', v['cap'], len(init), NG + NA + si, data(init + b'\0'))
            str_caps.append(v['cap'])
            si += 1
    put('strs', strs)
    put('fields', b''.join(struct.pack('<IBBH', M.fnv(f.encode()) or 1, M.FIELD_CAP, 0, NG + NA + NS + i)
                           for i, f in enumerate(sc.fields)))
    evs = bytearray()
    for e in sc.events:
        if e['kind'] not in (M.EV_KEY, M.EV_TAP, M.EV_COMMAND, M.EV_EVERY, M.EV_AFTER, M.EV_CHANGE, M.EV_DECL):
            raise Unsupported('%s: event %s: not lowered yet' % (at(e['line']), e.get('spec')))
        sx = S[e['script']]
        box, cell = [0, 0, 0, 0], [NONE] * 5
        if e['kind'] == M.EV_TAP:
            el = cx.el[e['uid']]
            box = [el['x'], el['y'], el['w'], el['h']]
            cell = [cx.cell_ix.get((e['uid'], p), NONE) for p in (0, 1, 2, 3, 13)]
            if el.get('hidden') and cell[4] == NONE:
                box = [0, 0, 0, 0]
        fn = NONE if e['act'] else sx.fn[e['fn']].vm
        npar = 0 if e['act'] else sx.fn[e['fn']].npar
        evs += struct.pack('<BBBBHHi4h5HH', e['kind'], e['script'], e['act'], npar, fn, 0, O.s32(e['param']), *box, *cell, 0)
    put('events', evs)
    binds, deps = bytearray(), []
    for bi, b in enumerate(sc.binds):
        sx = S[b['script']]
        if b['prop'] == M.B_DRAW:
            fn = sx.fn[b['node']].vm
            draw = sx.uses or DRAW_BUF
            cvi = plan['canvas'][sx.idx]['index']
        else:
            fn, draw, cvi = cx.bunits[bi].vm, 0, 0
        binds += struct.pack('<BBHHHHH', draw, b['script'], fn, len(deps), len(cx.bdeps[bi]), cvi, 0)
        deps += cx.bdeps[bi]
    put('binds', binds)
    put('deps', struct.pack('<%dH' % len(deps), *deps))
    put('cells', b''.join(struct.pack('<iBBH', cx.prop_init(u, p), p, 0, plan['cell_slot'][i])
                          for i, (u, p) in enumerate(cx.cells)))
    put('tweens', b''.join(struct.pack('<HH', c, 0) for c in cx.tweens))
    put('canvas', canvases)
    put('tiles', b''.join(struct.pack('<HHI', t['slot0'], 0, t['cost']) for t in plan['tiles']))
    texts = bytearray()
    for i, u in enumerate(cx.texts):
        e = cx.el[u]
        t = e.get('text') or b''
        t = t.encode() if isinstance(t, str) else bytes(t)
        texts += struct.pack('<HBBI', plan['text_slot'][i], min(e['cap'], 255), min(len(t), 255), data(t + b'\0'))
    put('texts', texts)
    put('strtab', cx.strtab + b'\0')
    decls = bytearray()
    for d in getattr(sc, 'decls', None) or []:  # as script.py encodes them (E decl records), slots made absolute
        ty, sx = d['ty'], S[d['script']]
        code = M.T_CODE['str'] if ty is None else M.T_CODE['enum'] if ty.startswith('e:') else M.T_CODE[ty]
        cap = int(d['type'][4:-1]) if ty is None else len(d['members']) if d['members'] else 0
        lo = hi = 0
        fl = (M.D_PARAM if d['kind'] == 'param' else 0) | (M.D_STR if ty is None else 0)
        if d['range'] is not None:
            fl |= M.D_RANGE
            lo, hi = (round(x * 65536) if ty == 'fix' else x for x in d['range'])
        if d['role']:
            fl |= (M.ROLES.index(d['role']) + 1) << 2
        slot = (sx.sbase if ty is None else sx.gbase) + d['slot'][1]
        decls += struct.pack('<IBBBBHHiiIHH', d['hash'], d['script'], code, fl, 0, slot, cap, lo, hi, d.get('stale') or 0,
                             (NG + NA + slot) if ty is None else slot, 0)
    put('decls', decls)
    n_decls = len(decls) // 28
    req = list(getattr(sc, 'natives', None) or [])  # REQ (ADR-0156 section 4): the sys/ numbers the scripts call
    if len(req) > 64:
        raise Unsupported('the scripts call %d different sys/ functions (the file holds at most 64)' % len(req))
    off_req = put('req', struct.pack('<%dH' % len(req), *req)) if req else 0
    while len(blob) % 4:
        blob.append(0)
    d = dict(n_globals=NG, n_cells=len(cx.cells), reg_words=D['reg_words'], n_dirty=NG + NA + NS + NF,
             n_events=len(sc.events), n_arrays=NA, n_tweens=len(cx.tweens), n_after=aft0, n_scripts=len(S),
             call_depth=D['call_depth'], n_canvas=ncanvas, n_tiles=len(plan['tiles']), arrays=arr_dims, strs=str_caps,
             fields=[M.FIELD_CAP] * NF, n_decls=n_decls,
             canvbuf=[c['w'] * c['h'] for _, c in sorted(plan['canvas'].items()) if c['buf_slot'] != 0xFF])
    ram = ram_bytes(d)
    struct.pack_into('<IIHHIII20HII18I', blob, 0, 0x5650444C, 0, 1, 144, len(blob), ram, pdp_crc,
                     len(S), len(cx.funcs), NG, d['n_dirty'], NA, NS, NF, len(sc.events),
                     len(sc.binds), len(deps), len(cx.cells), len(cx.tweens), ncanvas, len(plan['tiles']), len(cx.texts), aft0,
                     D['reg_words'], D['call_depth'], n_decls, len(req), len(cx.words), len(cx.strtab),
                     off['scripts'], off['funcs'], off['code'], off['ginit'], off['arrays'], off['strs'], off['fields'],
                     off['events'], off['binds'], off['deps'], off['cells'], off['tweens'], off['canvas'], off['tiles'],
                     off['texts'], off['strtab'], off['decls'], off_req)
    struct.pack_into('<I', blob, 4, zlib.crc32(bytes(blob[8:])) & 0xFFFFFFFF)
    return bytes(blob), ram


def compile_dom(path, sheets=None, opt=2, inline=True, script_only=False, out=None):
    """One path (ADR-0141 section 2): the scene compiler v2/compiler/dom2pdp.py lowers the scene and calls this file
    as its script backend. Every picture inside the .pdp (--embed), as this command always did.
    -> dict(pdp, dpv, stats, map, warnings). script_only: stop after the code (None: the script lowers)."""
    sys.path.insert(0, os.path.join(HERE, '..', 'compiler'))
    import dom2pdp
    try:
        c = dom2pdp.Compiler(path, out and out + '.pdp', embed=True, sheets=sheets, opt=opt, inline=inline,
                             report=out and out + '.json')
        rep = c.run(script_only)
    except dom2pdp.CompileError as ex:
        raise Unsupported(str(ex))
    if rep is None:
        return None
    if not c.vm:
        raise Unsupported('%s: no script in this scene' % path)
    return dict(pdp=c.pdp_bytes, dpv=c.dpv_bytes, stats=rep['vm'], map=c.script_map(),
                warnings=[w[1] for w in rep['warnings']])


def main(argv):
    if len(argv) < 3 or argv[1] != 'compile':
        print(__doc__)
        return 2
    src, out, sheets, opt, inline, want_map, script_only = argv[2], None, {}, 2, True, False, False
    i = 3
    while i < len(argv):
        a = argv[i]
        if a == '-o':
            i += 1
            out = argv[i]
        elif a == '--sheet':
            i += 1
            name, f = argv[i].split('=', 1)
            sheets[name] = open(f, 'rb').read()
        elif a in ('-O0', '-O1', '-O2'):
            opt = int(a[2])
        elif a == '--no-inline':
            inline = False
        elif a == '--map':
            want_map = True
        elif a == '--script-only':  # does the script lower? (no scene, no output)
            script_only = True
        else:
            print('unknown option', a)
            return 2
        i += 1
    out = out or os.path.splitext(src)[0]
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    try:
        r = compile_dom(src, sheets, opt, inline, script_only, out)
    except (Unsupported, O.AsmError, PR.DomError) as ex:
        print('dpvm: %s: %s' % (src, ex), file=sys.stderr)
        return 1
    if r is None:
        print('dpvm: %s: the script lowers' % src)
        return 0
    if want_map:
        open(out + '.map', 'w').write(r['map'])
    for w in r['warnings']:
        print('dpvm: warning: %s' % w, file=sys.stderr)
    return 0


if __name__ == '__main__':
    import dpvm  # one module object (dom2pdp's cells.py imports this file by name)
    sys.exit(dpvm.main(sys.argv))
