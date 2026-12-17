"""timeline.py: integer parameter tracks of the v3 compiler, evaluated exactly like the v2 runtime (V2_SPEC.md 3.4).

A Track is the value of one parameter over the slide clock: an initial value and sorted, non-overlapping pieces
(t0, t1, v0, v1, ease). Ease: LIN (linear), STEP (holds v0 until t1), SMOOTH (the v1 smoothstep curve as a 257-entry
table). Rule of the runtime: the last piece with t0 <= t decides; t >= t1 -> v1. Nothing here is fitted or chosen:
every v1 construct becomes fixed pieces (see dom2pdp.py), and compose() combines tracks at the union of their
breakpoints with one fixed rule."""

LIN, STEP, SMOOTH, LIN_DOWN, SMOOTH_DOWN, LIN_UP, SMOOTH_UP = 0, 1, 2, 3, 4, 5, 6
SEG_MAX = 1 << 24  # longest v2 segment (ms)
SUB_MS = 64  # compose(): longest linear piece where several inputs move and one of them is eased


def smooth_table():
    """v1's ease (rt.c ease(), RT_EASE_INOUT: smoothstep in Q15) sampled at 257 points, Q16."""
    out = []
    for i in range(257):
        p = i * 128
        p2 = (p * p) >> 15
        out.append(((p2 * (3 * 32768 - 2 * p)) >> 15) * 2)
    return out


SMOOTH_TAB = smooth_table()
# falling-ramp variants (v1_rounding): every entry but the last one higher by 1/65536, so that u = 0 gives exactly
# v0 for a piece written one higher, and an integer product rounds like v1's truncation
SMOOTH_DOWN_TAB = [v + 1 for v in SMOOTH_TAB[:256]] + [65536]
LIN_DOWN_TAB = [i * 256 + 1 for i in range(256)] + [65536]
# rising: entry 0 one lower (u = 0 gives v0 for a piece written one higher; a rising piece rounds 1 + floor)
SMOOTH_UP_TAB = [-1] + SMOOTH_DOWN_TAB[1:]
LIN_UP_TAB = [-1] + LIN_DOWN_TAB[1:]
TABLES = {SMOOTH: SMOOTH_TAB, SMOOTH_DOWN: SMOOTH_DOWN_TAB, LIN_DOWN: LIN_DOWN_TAB, SMOOTH_UP: SMOOTH_UP_TAB,
          LIN_UP: LIN_UP_TAB}


def piece_value(q, t):
    """value of piece q = (t0, t1, v0, v1, ease) at t >= t0 (runtime formula: u Q16, table, arithmetic shift)."""
    t0, t1, v0, v1, ease = q
    if t >= t1:
        return v1
    if ease == STEP:
        return v0
    d = t1 - t0
    u = min(65535, ((t - t0) << 16) // d)
    if ease in TABLES:
        tab = TABLES[ease]
        i, f = u >> 8, u & 255
        e = tab[i] + (((tab[i + 1] - tab[i]) * f) >> 8)
    else:
        e = u
    return v0 + (((v1 - v0) * e) >> 16)


class Track:
    """ceil: start times of the pieces v1 rounds up (v0 + ceil((v1 - v0) e)): a falling v1 lerp (rt.c truncates toward
    0) or a slide offset w - (w q >> 15); the others round down like the runtime (v1_rounding writes the difference)."""

    def __init__(self, init, pieces=(), ceil=()):
        self.init = int(init)
        self.ceil = set(ceil)
        self.pieces = sorted((int(a), int(b), int(c), int(d), int(e)) for a, b, c, d, e in pieces)
        for i in range(1, len(self.pieces)):
            assert self.pieces[i][0] >= self.pieces[i - 1][1], "overlapping pieces"

    def at(self, t, left=False):
        """value at t as the runtime computes it; left=True: the limit from below (a piece starting at t ignored)."""
        last = None
        for q in self.pieces:
            if q[0] < t or (q[0] == t and not left):
                last = q
            else:
                break
        if last is None:
            return self.init
        if left and last[1] == t and last[4] == STEP:
            return last[2]
        return piece_value(last, t)

    def breaks(self):
        out = set()
        for q in self.pieces:
            out.add(q[0])
            out.add(q[1])
        return out

    def varies(self):
        return bool(self.pieces)

    def values(self):
        vs = [self.init]
        for q in self.pieces:
            vs += [q[2], q[3]]
        return vs

    def shift(self, dt):
        return Track(self.init, [(a + dt, b + dt, c, d, e) for a, b, c, d, e in self.pieces], {c + dt for c in self.ceil})


def const(v):
    return Track(v)


class Builder:
    """Build a track left to right (non-decreasing times): set(t, v) = the value jumps to v at t and holds;
    ramp(t0, t1, v0, v1, ease) = v0 at t0 moving to v1 at t1. A jump not followed by a ramp from the same time
    becomes a 1 ms constant piece (the runtime has no other way to change a value)."""

    def __init__(self, init):
        self.init = int(init)
        self.ev = []  # ('s', t, v) | ('r', t0, t1, v0, v1, ease)

    def set(self, t, v):
        self.ev.append(("s", int(t), int(v)))

    def ramp(self, t0, t1, v0, v1, ease, ceil=False):
        if t1 <= t0 or v0 == v1:
            self.set(t0, v0)
            if t1 > t0:
                return
            self.set(t1, v1)
            return
        self.ev.append(("r", int(t0), int(t1), int(v0), int(v1), ease, bool(ceil)))

    def track(self):
        init, cur, ps, ceil = self.init, self.init, [], set()
        ev = self.ev
        for i, e in enumerate(ev):
            if e[0] == "r":
                ps.append(e[1:6])
                if e[6]:
                    ceil.add(e[1])
                cur = e[4]
                continue
            _, t, v = e
            nxt = ev[i + 1] if i + 1 < len(ev) else None
            if nxt is not None and nxt[1] == t:
                continue  # overridden by the next event at the same time
            if v == cur:
                continue
            if t == 0 and not ps:
                init = cur = v
                continue
            ps.append((t, t + 1, v, v, LIN))
            cur = v
        return Track(init, ps, ceil)


def compose(tracks, fn, ceil_of=None):
    """Track of fn(v_0, ..., v_n) where v_i = tracks[i](t). Fixed rule: breakpoints = union of every piece end; on
    each interval between two breakpoints the result is one piece from fn(values at its start) to fn(limits at its
    end); its ease is the ease of the one input that varies there when that input's piece spans exactly this
    interval, else linear; where several inputs move and one of them is eased, equal linear pieces of at most SUB_MS ms instead. Values
    at breakpoints are exact (runtime evaluation of the inputs). ceil_of(i, up): whether the result rounds up when
    input i alone moves (up: that input's piece rounds up); default: as the input."""
    bs = sorted(set().union(*[t.breaks() for t in tracks]))
    b = Builder(fn(*[t.init for t in tracks]))
    if not bs:
        return b.track()
    if bs[0] > 0:
        bs = [0] + bs
    for i, ta in enumerate(bs):
        va = fn(*[t.at(ta) for t in tracks])
        if i + 1 == len(bs):
            b.set(ta, va)
            break
        tb = bs[i + 1]
        vb = fn(*[t.at(tb, left=True) for t in tracks])
        mi = [k for k, t in enumerate(tracks) if any(q[0] <= ta and q[1] >= tb and q[2] != q[3] for q in t.pieces)]
        mq = [next(q for q in tracks[k].pieces if q[0] <= ta and q[1] >= tb) for k in mi]
        if len(mq) >= 2 and any(q[4] != LIN for q in mq):
            # several inputs move and one is not linear: linear pieces of <= SUB_MS, exact at their ends
            n = -(-(tb - ta) // SUB_MS)
            ts = [ta + (tb - ta) * k // n for k in range(n + 1)]
            for k in range(n):
                v0 = fn(*[t.at(ts[k]) for t in tracks])
                v1 = fn(*[t.at(ts[k + 1], left=True) for t in tracks])
                b.ramp(ts[k], ts[k + 1], v0, v1, LIN) if v0 != v1 else b.set(ts[k], v0)
            continue
        ease, up = LIN, False
        if len(mq) == 1 and mq[0][0] == ta and mq[0][1] == tb:
            ease = mq[0][4]
            up = mq[0][0] in tracks[mi[0]].ceil
            up = ceil_of(mi[0], up) if ceil_of else up
        if va == vb:
            b.set(ta, va)
        else:
            b.ramp(ta, tb, va, vb, ease, up)
    return b.track()


def clip(track, tend):
    """pieces cut at tend (a piece over tend ends there at its exact value, linear)."""
    ps = []
    for q in track.pieces:
        if q[0] >= tend:
            break
        if q[1] > tend:
            ps.append((q[0], tend, q[2], piece_value(q, tend), LIN if q[4] != STEP else STEP))
        else:
            ps.append(q)
    return Track(track.init, ps, {q[0] for q in ps if q[0] in track.ceil and q in track.pieces})


def split_long(track):
    """pieces longer than SEG_MAX cut into linear pieces with exact end values."""
    ps, keep = [], set()
    for q in track.pieces:
        t0, t1, v0, v1, e = q
        if t1 - t0 <= SEG_MAX:
            ps.append(q)
            if t0 in track.ceil:
                keep.add(t0)
            continue
        a, va = t0, v0
        while a < t1:
            b = min(t1, a + SEG_MAX)
            vb = piece_value(q, b)
            ps.append((a, b, va, vb, LIN if e != STEP else STEP))
            a, va = b, vb
    return Track(track.init, ps, keep)


def v1_rounding(track):
    """v1 rounds some pieces up: a falling lerp (rt.c lerp: a + trunc((b - a) e / 32768), C division toward 0) and a
    slide offset w - (w q >> 15) (both: v0 + ceil((v1 - v0) e)); the runtime rounds every piece down
    (v0 + ((v1 - v0) e >> 16), arithmetic shift). Fixed rule for a piece marked ceil (Track.ceil): written one higher
    (v0 + 1 -> v1 + 1) with the _DOWN (falling) / _UP (rising) table of its ease, whose u = 0 entry gives exactly v0,
    then its exact end value (a 1 ms piece) unless the next piece starts there. Measured against v1's formula: a
    falling smooth slide 192 px / 700 ms exact at 699 of 701 ms, 132 / 500 at all but 2. Used for X / Y only (a
    position one pixel off moves a whole picture; ALPHA one off is 1/255)."""
    ps, out = track.pieces, []
    for i, (t0, t1, v0, v1, e) in enumerate(ps):
        if t0 in track.ceil and v1 != v0 and e in (LIN, SMOOTH):
            tab = {(LIN, False): LIN_DOWN, (SMOOTH, False): SMOOTH_DOWN, (LIN, True): LIN_UP,
                   (SMOOTH, True): SMOOTH_UP}[(e, v1 > v0)]
            out.append((t0, t1, v0 + 1, v1 + 1, tab))
            if not (i + 1 < len(ps) and ps[i + 1][0] == t1):
                out.append((t1, t1 + 1, v1, v1, LIN))
        else:
            out.append((t0, t1, v0, v1, e))
    return Track(track.init, out)
