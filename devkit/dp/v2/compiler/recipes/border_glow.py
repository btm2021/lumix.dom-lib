"""border/glow -> four COV8 strips (coverage 255 - d * 200 / wd, width 3) in white, the breathing alpha
100 + 155 sin8(64 t) / 255 as the layers' alpha (period 1024 ms in 8 linear pieces, a loop when nothing else moves)."""
from recipes import _util as U
from recipes import _border as BD

P = U.P


def build(ctx):
    st, per0, wd = BD.strips(ctx, 3)
    out = []
    gain = U.Curve.periodic(lambda tm: 100 + U.div255(U.sin8(tm * 64) * 155), 8, 1024)
    for box, cells, w, h in st:
        cov = [255 - d * 200 // wd for s, d in cells]
        out.append(U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.cov8_asset(w, h, cov, spans=False)],
                           params={P.K0: 0xFFFFFF}, gain=gain, box=box, at=box[:2], name="glow"))
    return out
