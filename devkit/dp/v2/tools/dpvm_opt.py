"""dpvm_opt.py: back end of the script VM compiler (dpvm.py): three-address IR, optimiser, register allocation,
assembler. Opcode and syscall numbers come from ../src/dp_vm_internal.h (one source of truth).

IR instruction: [op, d, a, b, x]; d, a, b = virtual registers (ints) or None, x = immediate / label / tuple.
  vreg >= 0: params (0..npar-1), locals and temporaries; vreg -1-k: outgoing argument slot k (the callee's r[k]).
  LABEL x | PRE x / LEND x (loop markers: preheader, end) | CONST d x | MOV d a | <binary> d a b | <unary> d a
  JMP x | JZ a x | JNZ a x | GLD d x | GST a x | GSTD a x | ALD d a x=(arr, bytes) | AST a b x=(arr, bytes, dirty)
  CHK a x | PGET d x | PSET a x | CALL x=(fn, nargs) | SYS x=(name, nargs, c, word, has_result) | RAND d a
  RET a | RET0
"""
import os
import re
import struct

M32 = 0xFFFFFFFF
I32_MIN, I32_MAX = -(1 << 31), (1 << 31) - 1


def s32(v):
    v &= M32
    return v - (1 << 32) if v & 0x80000000 else v


def load_ops():
    src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'dp_vm_internal.h')).read()

    def names(macro):
        body = src.split('#define %s(X)' % macro)[1].split('\nenum')[0]
        return re.findall(r'X\((\w+)\)', re.sub(r'/\*.*?\*/', '', body, flags=re.S))
    return {n: i for i, n in enumerate(names('DPVM_OPS'))}, {n: i for i, n in enumerate(names('DPVM_SYS'))}


OPN, SYSN = load_ops()


def tdiv(a, b):  # C division (truncating)
    q = abs(a) // abs(b)
    return q if (a < 0) == (b < 0) else -q


def binop(op, a, b):
    """rt_script.c binop() on int32 values; None = the operation faults (division by zero)."""
    if op == 'ADD': return s32(a + b)
    if op == 'SUB': return s32(a - b)
    if op == 'MUL': return s32(a * b)
    if op == 'DIV': return None if b == 0 else s32(-a) if b == -1 else tdiv(a, b)
    if op == 'MOD': return None if b == 0 else 0 if b == -1 else a - tdiv(a, b) * b
    if op == 'AND': return a & b
    if op == 'OR': return a | b
    if op == 'XOR': return a ^ b
    if op == 'SHL': return s32(a << (b & 31))
    if op == 'SHR': return a >> (b & 31)
    if op == 'EQ': return int(a == b)
    if op == 'NE': return int(a != b)
    if op == 'LT': return int(a < b)
    if op == 'LE': return int(a <= b)
    if op == 'MULQ': return s32((a * b) >> 16)
    if op == 'DIVQ': return None if b == 0 else s32(tdiv(a * 65536, b))
    if op == 'MIN': return min(a, b)
    if op == 'MAX': return max(a, b)
    raise KeyError(op)


def unop(op, a):
    if op == 'NEG': return s32(-a)
    if op == 'NOT': return int(a == 0)
    if op == 'BNOT': return ~a
    if op == 'ABS': return s32(-a) if a < 0 else a
    raise KeyError(op)


PURE2 = {'ADD', 'SUB', 'MUL', 'AND', 'OR', 'XOR', 'SHL', 'SHR', 'MULQ', 'MIN', 'MAX', 'EQ', 'NE', 'LT', 'LE'}
FAULT2 = {'DIV', 'MOD', 'DIVQ'}
PURE1 = {'NEG', 'NOT', 'BNOT', 'ABS'}
COMM = {'ADD', 'MUL', 'AND', 'OR', 'XOR', 'MIN', 'MAX', 'EQ', 'NE'}
IMM2 = {'ADDI', 'MULI', 'ANDI', 'SHLI', 'SHRI', 'EQI', 'NEI', 'LTI', 'LEI', 'GTI', 'GEI'}
JCC = {'JEQ', 'JNE', 'JLT', 'JLE'}
JCI = {'JEQI', 'JNEI', 'JLTI', 'JLEI', 'JGTI', 'JGEI'}
JUMPS = {'JMP', 'JZ', 'JNZ'} | JCC | JCI
ENDS = {'JMP', 'RET', 'RET0'}


def A(k):
    return -1 - k


class Fn:
    def __init__(self, name, npar):
        self.name, self.npar, self.code, self.nv, self.nl = name, npar, [], npar, 0
        self.maxargs = 0

    def new(self):
        self.nv += 1
        return self.nv - 1

    def label(self):
        self.nl += 1
        return self.nl - 1

    def emit(self, op, d=None, a=None, b=None, x=None):
        self.code.append([op, d, a, b, x])

    def call(self, target, args, want):
        """CALL / SYS with its argument moves; target: ('CALL', fn) or ('SYS', name, c, word, has_result)."""
        for i, v in enumerate(args):
            self.emit('MOV', A(i), v)
        self.maxargs = max(self.maxargs, len(args), 1)
        if target[0] == 'CALL':
            self.emit('CALL', x=(target[1], len(args)))
        else:
            self.emit('SYS', x=(target[1], len(args), target[2], target[3], target[4]))
        if want:
            d = self.new()
            self.emit('MOV', d, A(0))
            return d
        return None


def label_of(i):
    return i[4][1] if i[0] in JCI else i[4]


def uses(i):
    u = [r for r in (i[2], i[3]) if r is not None]
    if i[0] in ('CALL', 'SYS'):
        u += [A(k) for k in range(i[4][1])]
    return u


def defs(i, f):
    if i[0] == 'CALL':
        return [A(k) for k in range(f.maxargs)]
    if i[0] == 'SYS':  # the VM may overwrite its arguments; the result is r[base]
        return [A(k) for k in range(max(i[4][1], 1 if i[4][4] else 0))]
    return [i[1]] if i[1] is not None else []


def blocks(code):
    """[(start, end)] of basic blocks."""
    cut = {0}
    for k, i in enumerate(code):
        if i[0] == 'LABEL':
            cut.add(k)
        elif i[0] in JUMPS or i[0] in ('RET', 'RET0'):
            cut.add(k + 1)
    cut = sorted(c for c in cut if c < len(code))
    return [(s, e) for s, e in zip(cut, cut[1:] + [len(code)])]


def liveness(f):
    code = f.code
    bl = blocks(code)
    lab = {code[s][4]: bi for bi, (s, e) in enumerate(bl) if code[s][0] == 'LABEL'}
    succ, use, dfn = [], [], []
    for bi, (s, e) in enumerate(bl):
        u, d = set(), set()
        for i in code[s:e]:
            u |= set(uses(i)) - d
            d |= set(defs(i, f))
        use.append(u)
        dfn.append(d)
        last = code[e - 1]
        sc = []
        if last[0] in JUMPS:
            sc.append(lab[label_of(last)])
        if last[0] not in ENDS and bi + 1 < len(bl):
            sc.append(bi + 1)
        succ.append(sc)
    lin = [set() for _ in bl]
    lout = [set() for _ in bl]
    ch = True
    while ch:
        ch = False
        for bi in range(len(bl) - 1, -1, -1):
            o = set()
            for s in succ[bi]:
                o |= lin[s]
            n = use[bi] | (o - dfn[bi])
            if o != lout[bi] or n != lin[bi]:
                lout[bi], lin[bi], ch = o, n, True
    return bl, succ, lin, lout


def single_defs(f):
    n = {}
    for i in f.code:
        for d in defs(i, f):
            n[d] = n.get(d, 0) + 1
    for p in range(f.npar):
        n[p] = n.get(p, 0) + 1
    return n


def sd_consts(f):
    n = single_defs(f)
    return {i[1]: i[4] for i in f.code if i[0] == 'CONST' and n.get(i[1]) == 1}


def pure(i, sdc):
    op = i[0]
    if op in ('CONST', 'MOV', 'GLD', 'PGET', 'ALD') or op in PURE2 or op in PURE1 or op in IMM2:
        return True
    return op in FAULT2 and sdc.get(i[3], 0) != 0


def local_opt(f):
    """Per basic block: constant and copy propagation, folding, common subexpressions, load forwarding."""
    code = f.code
    sdc = sd_consts(f)
    for s, e in blocks(code):
        const, copy, avail = dict(sdc), {}, {}

        def kill(v):
            if v not in sdc:
                const.pop(v, None)
            copy.pop(v, None)
            for k in [k for k, r in copy.items() if r == v]:
                del copy[k]
            for k in [k for k, r in avail.items() if r == v or (k[0] not in ('GLD', 'PGET') and v in k[1:])]:
                del avail[k]
        for i in code[s:e]:
            if i[2] is not None:
                i[2] = copy.get(i[2], i[2])
            if i[3] is not None:
                i[3] = copy.get(i[3], i[3])
            op, d, a, b, x = i
            ca, cb = const.get(a), const.get(b)
            v = None
            if (op in PURE2 or op in FAULT2) and ca is not None and cb is not None:
                v = binop(op, ca, cb)
            elif op in PURE1 and ca is not None:
                v = unop(op, ca)
            elif op == 'MOV' and ca is not None:
                v = ca
            if v is not None:
                i[:] = ['CONST', d, None, None, v]
            elif op in ('JZ', 'JNZ') and ca is not None:
                i[:] = ['JMP', None, None, None, x] if (ca == 0) == (op == 'JZ') else ['NOP', None, None, None, None]
            elif (op in ('ADD', 'OR', 'XOR', 'SHL', 'SHR', 'SUB') and cb == 0) or (op in ('MUL', 'DIV') and cb == 1) or \
                    (op == 'AND' and cb == -1) or (op == 'MULQ' and cb == 65536):
                i[:] = ['MOV', d, a, None, None]
            elif (op in ('ADD', 'OR', 'XOR') and ca == 0) or (op == 'MUL' and ca == 1) or (op == 'MULQ' and ca == 65536):
                i[:] = ['MOV', d, b, None, None]
            op, d, a, b, x = i
            key = None
            if op in PURE2 or op in PURE1 or op in FAULT2:
                key = (op,) + (tuple(sorted((a, b))) if op in COMM else (a, b))
            elif op in ('GLD', 'PGET'):
                key = (op, x)
            if key is not None and key in avail:
                i[:] = ['MOV', d, avail[key], None, None]
                op, a, key = 'MOV', avail[key], None
            for r in defs(i, f):
                kill(r)
            if op == 'CONST':
                const[d] = x
            elif op == 'MOV':
                if a != d:
                    copy[d] = a
                if a in const:
                    const[d] = const[a]
            elif key is not None and d not in (a, b):
                avail[key] = d
            if op in ('GST', 'GSTD'):
                avail[('GLD', x)] = a
            elif op == 'PSET':
                avail.pop(('PGET', x), None)
            elif op == 'CALL':
                for k in [k for k in avail if k[0] in ('GLD', 'PGET')]:
                    del avail[k]
    f.code = [i for i in code if i[0] != 'NOP' and not (i[0] == 'MOV' and i[1] == i[2])]


def unreachable(f):
    code = f.code
    bl, succ, _, _ = liveness(f)
    seen, todo = set(), [0] if bl else []
    while todo:
        b = todo.pop()
        if b not in seen:
            seen.add(b)
            todo += succ[b]
    out = []
    for bi, (s, e) in enumerate(bl):
        for i in code[s:e]:
            if bi in seen or i[0] in ('LABEL', 'PRE', 'LEND'):
                out.append(i)
    f.code = out


def dce(f):
    while True:
        sdc = sd_consts(f)
        bl, _, _, lout = liveness(f)
        code, dead = f.code, set()
        for bi, (s, e) in enumerate(bl):
            live = set(lout[bi])
            for k in range(e - 1, s - 1, -1):
                i = code[k]
                if i[1] is not None and i[1] not in live and pure(i, sdc):
                    dead.add(k)
                    continue
                live -= set(defs(i, f))
                live |= set(uses(i))
        if not dead:
            return
        f.code = [i for k, i in enumerate(code) if k not in dead]


def licm(f, writes=None):
    """Hoist loop-invariant pure instructions to the loop preheader (PRE marker). Loops are the PRE..LEND regions,
    innermost first. writes: fn index -> set of globals a call may write (None: any)."""
    regs = []
    open_ = {}
    for k, i in enumerate(f.code):
        if i[0] == 'PRE':
            open_[i[4]] = k
        elif i[0] == 'LEND':
            regs.append((k - open_[i[4]], i[4]))
    moved = 0
    for _, lid in sorted(regs):
        while True:
            code = f.code
            p = next(k for k, i in enumerate(code) if i[0] == 'PRE' and i[4] == lid)
            q = next(k for k, i in enumerate(code) if i[0] == 'LEND' and i[4] == lid)
            nd = single_defs(f)
            inloop, stored, anycall = set(), set(), False
            for i in code[p:q]:
                inloop |= set(defs(i, f))
                if i[0] in ('GST', 'GSTD'):
                    stored.add(i[4])
                elif i[0] == 'CALL':
                    w = None if writes is None else writes.get(i[4][0])
                    if w is None:
                        anycall = True
                    else:
                        stored |= w
            pick = None
            for k in range(p + 1, q):
                i = code[k]
                op, d = i[0], i[1]
                if d is None or d < 0 or nd.get(d) != 1:
                    continue
                if not (op == 'CONST' or op in PURE2 or op in PURE1 or op in IMM2 or
                        (op == 'GLD' and not anycall and i[4] not in stored)):
                    continue
                if any(r in inloop for r in (i[2], i[3]) if r is not None):
                    continue
                pick = k
                break
            if pick is None:
                break
            ins = f.code.pop(pick)
            f.code.insert(p, ins)
            moved += 1
    return moved


NEG_J = {'EQ': 'NE', 'NE': 'EQ', 'EQI': 'NEI', 'NEI': 'EQI', 'LTI': 'GEI', 'LEI': 'GTI', 'GTI': 'LEI', 'GEI': 'LTI'}


def select(f):
    """Immediate forms and fused compare-and-branch."""
    sdc = sd_consts(f)

    def s8(v):
        return v is not None and -128 <= v <= 127
    for i in f.code:
        op, d, a, b, x = i
        ca, cb = sdc.get(a), sdc.get(b)
        if op == 'ADD' and s8(cb): i[:] = ['ADDI', d, a, None, cb]
        elif op == 'ADD' and s8(ca): i[:] = ['ADDI', d, b, None, ca]
        elif op == 'SUB' and cb is not None and s8(-cb): i[:] = ['ADDI', d, a, None, -cb]
        elif op == 'MUL' and cb is not None and cb > 0 and cb & (cb - 1) == 0: i[:] = ['SHLI', d, a, None, cb.bit_length() - 1]
        elif op == 'MUL' and ca is not None and ca > 0 and ca & (ca - 1) == 0: i[:] = ['SHLI', d, b, None, ca.bit_length() - 1]
        elif op == 'MUL' and s8(cb): i[:] = ['MULI', d, a, None, cb]
        elif op == 'MUL' and s8(ca): i[:] = ['MULI', d, b, None, ca]
        elif op == 'AND' and cb is not None and 0 <= cb <= 255: i[:] = ['ANDI', d, a, None, cb]
        elif op == 'AND' and ca is not None and 0 <= ca <= 255: i[:] = ['ANDI', d, b, None, ca]
        elif op in ('SHL', 'SHR') and cb is not None: i[:] = [op + 'I', d, a, None, cb & 31]
        elif op in ('EQ', 'NE') and s8(cb): i[:] = [op + 'I', d, a, None, cb]
        elif op in ('EQ', 'NE') and s8(ca): i[:] = [op + 'I', d, b, None, ca]
        elif op == 'LT' and s8(cb): i[:] = ['LTI', d, a, None, cb]
        elif op == 'LT' and s8(ca): i[:] = ['GTI', d, b, None, ca]
        elif op == 'LE' and s8(cb): i[:] = ['LEI', d, a, None, cb]
        elif op == 'LE' and s8(ca): i[:] = ['GEI', d, b, None, ca]
    nuse, ndef = {}, single_defs(f)
    for i in f.code:
        for r in uses(i):
            nuse[r] = nuse.get(r, 0) + 1
    code = f.code
    for k in range(1, len(code)):
        j, c = code[k], code[k - 1]
        if j[0] not in ('JZ', 'JNZ') or c[1] != j[2] or nuse.get(j[2]) != 1 or ndef.get(j[2]) != 1:
            continue
        op, a, b, x = c[0], c[2], c[3], c[4]
        if op == 'NOT':
            code[k] = ['JNZ' if j[0] == 'JZ' else 'JZ', None, a, None, j[4]]
        elif op in ('EQ', 'NE', 'LT', 'LE'):
            if j[0] == 'JZ':
                op, a, b = (NEG_J[op], a, b) if op in NEG_J else ('LE' if op == 'LT' else 'LT', b, a)
            code[k] = ['J' + op, None, a, b, j[4]]
        elif op in NEG_J:
            code[k] = ['J' + (NEG_J[op] if j[0] == 'JZ' else op), None, a, None, (x, j[4])]
        else:
            continue
        code[k - 1] = ['NOP', None, None, None, None]
    f.code = [i for i in code if i[0] != 'NOP']


def coalesce_args(f):
    """t = ...; MOV A_k, t  ->  A_k = ...  when t has that one use and nothing touches A_k in between."""
    nuse, ndef = {}, single_defs(f)
    for i in f.code:
        for r in uses(i):
            nuse[r] = nuse.get(r, 0) + 1
    code = f.code
    for k, i in enumerate(code):
        if i[0] != 'MOV' or i[1] >= 0 or i[2] < f.npar or nuse.get(i[2]) != 1 or ndef.get(i[2]) != 1:
            continue
        slot, t = i[1], i[2]
        p = k - 1
        while p >= 0:
            c = code[p]
            if c[0] in ('LABEL', 'CALL', 'SYS', 'NOP') and c[0] != 'NOP' or c[0] in JUMPS or c[0] in ('RET', 'RET0'):
                p = -1
                break
            if c[1] == t:
                break
            if slot in uses(c) or slot in defs(c, f):
                p = -1
                break
            p -= 1
        if p >= 0:
            code[p][1] = slot
            code[k] = ['NOP', None, None, None, None]
    f.code = [i for i in code if i[0] != 'NOP']


def thread_jumps(f):
    """Jumps to a label followed by an unconditional jump go to its target; a jump to the next instruction goes."""
    while True:
        code = f.code
        nxt = {}
        for k, i in enumerate(code):
            if i[0] == 'LABEL':
                j = k + 1
                while j < len(code) and code[j][0] in ('LABEL', 'PRE', 'LEND'):
                    j += 1
                if j < len(code) and code[j][0] == 'JMP' and code[j][4] != i[4]:
                    nxt[i[4]] = code[j][4]
        ch = False
        for i in code:
            if i[0] in JUMPS:
                t = label_of(i)
                seen = set()
                while t in nxt and t not in seen:
                    seen.add(t)
                    t = nxt[t]
                if t != label_of(i):
                    i[4] = (i[4][0], t) if i[0] in JCI else t
                    ch = True
        out = []
        for k, i in enumerate(code):
            if i[0] in JUMPS:
                j = k + 1
                hit = False
                while j < len(code) and code[j][0] in ('LABEL', 'PRE', 'LEND'):
                    hit = hit or (code[j][0] == 'LABEL' and code[j][4] == label_of(i))
                    j += 1
                if hit:
                    ch = True
                    continue
            out.append(i)
        f.code = out
        if not ch:
            return


def optimise(f, writes=None, level=2):
    if level >= 1:
        for _ in range(3):
            local_opt(f)
            unreachable(f)
            dce(f)
        if level >= 2:
            f.hoisted = licm(f, writes)
            local_opt(f)
            dce(f)
        select(f)
        dce(f)
        thread_jumps(f)
        unreachable(f)
        coalesce_args(f)
    else:
        f.hoisted = 0
    f.code = [i for i in f.code if i[0] not in ('PRE', 'LEND')]


def regalloc(f):
    """Greedy colouring of the interference graph. Sets f.reg (vreg -> register) and f.frame (registers below the
    outgoing argument area)."""
    code = f.code
    bl, _, _, lout = liveness(f)
    adj, order, pref = {}, [], {}

    def node(v):
        if v >= 0 and v not in adj:
            adj[v] = set()
            order.append(v)
    for p in range(f.npar):
        node(p)
    for i in code:
        for r in defs(i, f) + uses(i):
            node(r)
    for bi, (s, e) in enumerate(bl):
        live = set(lout[bi])
        for k in range(e - 1, s - 1, -1):
            i = code[k]
            ds = [d for d in defs(i, f) if d >= 0]
            for d in ds:
                for o in live:
                    if o >= 0 and o != d and not (i[0] == 'MOV' and o == i[2]):
                        adj[d].add(o)
                        adj[o].add(d)
            if i[0] == 'MOV' and i[1] >= 0 and i[2] >= 0:
                pref.setdefault(i[1], []).append(i[2])
                pref.setdefault(i[2], []).append(i[1])
            live -= set(defs(i, f))
            live |= set(uses(i))
    for a in range(f.npar):  # every parameter holds its register from the entry on
        for b in range(f.npar):
            if a != b:
                adj[a].add(b)
    reg = {p: p for p in range(f.npar)}
    for v in order:
        if v in reg:
            continue
        taken = {reg[o] for o in adj[v] if o in reg}
        c = next((reg[o] for o in pref.get(v, []) if o in reg and reg[o] not in taken), None)
        if c is None:
            c = 0
            while c in taken:
                c += 1
        reg[v] = c
    f.reg = reg
    f.frame = max([f.npar] + [c + 1 for c in reg.values()])


class AsmError(Exception):
    pass


def assemble(funcs):
    """funcs: [Fn] after regalloc. Returns (code words, function offsets)."""
    words, offs = [], []
    for f in funcs:
        def R(v):
            r = f.reg[v] if v >= 0 else f.frame + (-1 - v)
            if r > 255:
                raise AsmError('%s: more than 256 registers' % f.name)
            return r
        code = f.code
        long_ = set()
        while True:
            pos, labels, p = [], {}, 0
            for k, i in enumerate(code):
                pos.append(p)
                op = i[0]
                if op == 'LABEL':
                    labels[i[4]] = p
                elif op == 'CONST':
                    p += 1 if -32768 <= i[4] <= 32767 else 2
                elif op == 'MOV':
                    p += 0 if R(i[1]) == R(i[2]) else 1
                elif op == 'SYS':
                    p += 1 if i[4][3] is None else 2
                elif op in JCC or op in JCI:
                    p += 2 if k in long_ else 1
                else:
                    p += 1
            grew = False
            for k, i in enumerate(code):
                if (i[0] in JCC or i[0] in JCI) and k not in long_:
                    if not -128 <= labels[label_of(i)] - (pos[k] + 1) <= 127:
                        long_.add(k)
                        grew = True
            if not grew:
                break
        out = []

        def w(op, a=0, b=0, c=0):
            out.append(OPN[op] | (a & 255) << 8 | (b & 255) << 16 | (c & 255) << 24)

        def wi(op, a, imm):
            if not -32768 <= imm <= 65535:
                raise AsmError('%s: operand of %s out of range (%d)' % (f.name, op, imm))
            out.append(OPN[op] | (a & 255) << 8 | (imm & 0xFFFF) << 16)
        for k, i in enumerate(code):
            op, d, a, b, x = i
            assert len(out) == pos[k], (f.name, k, i)
            if op == 'LABEL':
                pass
            elif op == 'CONST':
                if -32768 <= x <= 32767:
                    wi('LI', R(d), x)
                else:
                    w('LIW', R(d))
                    out.append(x & M32)
            elif op == 'MOV':
                if R(d) != R(a):
                    w('MOV', R(d), R(a))
            elif op in PURE2 or op in FAULT2:
                w(op, R(d), R(a), R(b))
            elif op in PURE1:
                w(op, R(d), R(a))
            elif op in IMM2:
                w(op, R(d), R(a), x)
            elif op == 'JMP':
                wi('JMP', 0, labels[x] - (pos[k] + 1))
            elif op in ('JZ', 'JNZ'):
                wi(op, R(a), labels[x] - (pos[k] + 1))
            elif op in JCC or op in JCI:
                lab = labels[label_of(i)]
                o2 = R(b) if op in JCC else x[0]
                if k in long_:  # inverted branch over a JMP
                    if op in JCC:
                        inv = {'JEQ': ('JNE', a, b), 'JNE': ('JEQ', a, b), 'JLT': ('JLE', b, a), 'JLE': ('JLT', b, a)}[op]
                        w(inv[0], R(inv[1]), R(inv[2]), 1)
                    else:
                        w('J' + NEG_J[op[1:]], R(a), o2, 1)
                    wi('JMP', 0, lab - (pos[k] + 2))
                else:
                    w(op, R(a), o2, lab - (pos[k] + 1))
            elif op == 'GLD':
                wi('GLD', R(d), x)
            elif op in ('GST', 'GSTD'):
                wi(op, R(a), x)
            elif op == 'ALD':
                w('ALDB' if x[1] else 'ALDW', R(d), x[0], R(a))
            elif op == 'AST':
                w('AST' + ('B' if x[1] else 'W') + ('D' if x[2] else ''), R(a), x[0], R(b))
            elif op == 'CHK':
                w('CHK', R(a), x)
            elif op == 'PGET':
                wi('PGET', R(d), x)
            elif op == 'PSET':
                wi('PSET', R(a), x)
            elif op == 'CALL':
                wi('CALL', f.frame, x[0])
            elif op == 'SYS':
                w('SYS', SYSN[x[0]], f.frame, x[2])
                if x[3] is not None:
                    out.append(x[3] & M32)
            elif op == 'RAND':
                w('RAND', R(d), R(a))
            elif op == 'RET':
                w('RET', R(a))
            elif op == 'RET0':
                w('RET0')
            else:
                raise AsmError('%s: unknown IR op %s' % (f.name, op))
        offs.append(len(words))
        words += out
    words.append(OPN['HALT'])
    return words, offs


def dis(words, offs, names):
    """Listing of a code blob (debug, --map)."""
    opn = {v: k for k, v in OPN.items()}
    sysn = {v: k for k, v in SYSN.items()}
    start = {o: n for o, n in zip(offs, names)}
    out, p = [], 0
    while p < len(words):
        if p in start:
            out.append('%s:' % start[p])
        w = words[p]
        op, a, b, c = opn.get(w & 255, '?'), (w >> 8) & 255, (w >> 16) & 255, w >> 24
        i16 = s32((w >> 16) << 16) >> 16
        s = '%5d  %-6s' % (p, op)
        if op == 'SYS':
            s += '%s base r%d c=%d' % (sysn.get(a, '?'), b, c)
        elif op in ('LI', 'JZ', 'JNZ', 'GLD', 'GST', 'GSTD', 'PGET', 'PSET', 'CALL'):
            s += 'r%d, %d' % (a, i16)
        elif op == 'JMP':
            s += '%+d' % i16
        elif op == 'LIW':
            p += 1
            s += 'r%d, %d' % (a, s32(words[p]))
        else:
            s += 'r%d, %d, %d' % (a, b, c)
        out.append(s)
        p += 1
    return '\n'.join(out)


if __name__ == '__main__':  # self-check: folding, a loop through the whole back end
    assert binop('DIV', -7, 2) == -3 and binop('MOD', -7, 2) == -1 and binop('DIV', I32_MIN, -1) == I32_MIN
    assert binop('MULQ', 3 << 16, 1 << 15) == 3 << 15 and binop('DIVQ', 1 << 16, 3) == 1431655765
    assert binop('SHL', 1, 33) == 2 and binop('DIV', 1, 0) is None and unop('ABS', I32_MIN) == I32_MIN
    f = Fn('t', 1)
    s, i, c = f.new(), f.new(), f.new()
    f.emit('CONST', s, x=0)
    f.emit('CONST', i, x=0)
    f.emit('PRE', x=0)
    f.emit('LABEL', x=0)
    f.emit('CONST', c, x=3)
    t = f.new()
    f.emit('MUL', t, 0, c)
    f.emit('ADD', s, s, t)
    one = f.new()
    f.emit('CONST', one, x=1)
    f.emit('ADD', i, i, one)
    ten, cc = f.new(), f.new()
    f.emit('CONST', ten, x=10)
    f.emit('LT', cc, i, ten)
    f.emit('JNZ', a=cc, x=0)
    f.emit('LEND', x=0)
    f.emit('RET', a=s)
    optimise(f)
    regalloc(f)
    words, offs = assemble([f])
    assert f.hoisted >= 1 and len(words) <= 9, (f.hoisted, dis(words, offs, ['t']))
    print('dpvm_opt self-check ok: %d words' % len(words))
    print(dis(words, offs, ['t']))
