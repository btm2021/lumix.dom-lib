"""border/chase -> INDEXED perimeter strips: map = 1 + (-lamp) mod 3 on the lamps, 0 (transparent) between them;
a 6-entry palette rotated by K1 = floor(8 t / 1000) gives v1's stepping (every third lamp amber, others dim)."""
from recipes import _util as U
from recipes import _border as BD

P = U.P


def build(ctx, c0=0xFFB400, width=1):
    st, per0, wd = BD.strips(ctx, width)
    sp = max(3, 2 * wd)
    ch_n = max(3, (per0 // sp) // 3 * 3)
    lamp_n = min(wd, sp - 1) * ch_n
    alt = U.scale(c0, 46)
    pal = [c0 if j % 3 == 1 else alt for j in range(6)]
    pal_a = P.pal_asset(pal)
    out = []
    for box, cells, w, h in st:
        idx = []
        for s, d in cells:
            k, rem = s * ch_n // per0, s * ch_n % per0
            idx.append(0 if rem >= lamp_n else 1 + ((-k) % 3))
        out.append(U.LSpec(P.KIND_INDEXED, P.B_OVER, refs=[P.idx8_asset(w, h, idx), pal_a], flags=P.LF_IDX0T,
                           params={P.K0: 1}, curves={P.K1: U.Curve.linear(0, 8, 1000)}, box=box, at=box[:2], name="chase"))
    return out
