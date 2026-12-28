"""text/shine -> the text drawn again over itself, ADD, coloured by a moving light band (GLYPH + band map, K1 linear).
v1: a diagonal band of white light (x + y) sweeping at 60 px/s; here the band is vertical (no y term)."""
from recipes import _util as U

P = U.P


def filter(t, ctx):
    w, h = ctx.w, ctx.h
    bw = 6 + h // 8
    period = w + h + 2 * bw + w // 2
    band = []
    for i in range(period):
        d = min(i, period - i)
        band.append((bw - d) * 255 // bw * 220 // 255 if d < bw else 0)
    cmap = P.rgb_asset(period, 1, band, band, band)
    # map column = x_box + K1; band centre at column 0 -> K1 = h/2 + bw - 60 t / 1000
    t.above.append(U.LSpec("text", P.B_ADD, refs=[None, cmap], curves={P.K1: U.Curve.linear(h // 2 + bw + t.ox, -6, 100)},
                           name="shine"))
