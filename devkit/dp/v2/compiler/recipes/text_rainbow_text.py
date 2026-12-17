"""text/rainbow-text -> the text layer coloured by a hue map (one turn over the box width) scrolling left: GLYPH +
colour map wq x 1, K1 = ox - 8 wq t / 65536 (v1: hue(x * 65536 / wq - 8 t), x in the instance box)."""
from recipes import _util as U

P = U.P


def filter(t, ctx):
    wq = max(ctx.w, 16)
    cols = [U.hue(i * 65536 // wq) for i in range(wq)]
    t.cmap = P.rgb_asset(wq, 1, [U.R(c) for c in cols], [U.G(c) for c in cols], [U.B(c) for c in cols])
    t.curves[P.K1] = U.Curve.linear(t.ox, -8 * wq, 65536)
