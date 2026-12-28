"""border/rainbow -> INDEXED perimeter strips: map = 1 + s * 255 / per0, 256-entry palette of v1's red-green-blue-
magenta cycle, rotated by K1 (v1: pos = s / per0 turns - 64 t / 65536)."""
from recipes import _util as U
from recipes import _border as BD

P = U.P


def build(ctx):
    st, per0, wd = BD.strips(ctx, 1)
    cols = [0xFF0000, 0x00FF00, 0x0000FF, 0xFF00FF]
    pal_a = P.pal_asset([U.pal_at(cols, (j - 1) * 65536 // 255) for j in range(256)])
    out = []
    for box, cells, w, h in st:
        idx = [1 + s * 254 // per0 for s, d in cells]
        out.append(U.LSpec(P.KIND_INDEXED, P.B_OVER, refs=[P.idx8_asset(w, h, idx), pal_a], flags=P.LF_IDX0T,
                           params={P.K0: 1}, curves={P.K1: U.Curve.linear(0, -64 * 255, 65536)}, box=box, at=box[:2], name="rainbow"))
    return out
