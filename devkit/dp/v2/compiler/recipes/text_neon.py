"""text/neon -> halo (COV8 from the lit text, 2 px around it, v1 5x5 weights and soft saturation 63, tint cyan) under
a tube drawn instead of the text: white-hot edge pixels (COV1) + body pixels (COV1). The halo's alpha carries v1's
slow gain 170..255 (sin8(6 t), 16 linear pieces per period) times the text's alpha; v1's random 90 ms flicker to
110 is not expressed."""
from recipes import _util as U

P = U.P
WV = [10, 18, 28, 40, 60]
WI = [[2, 4, None, 4, 2], [1, 3, 4, 3, 1], [0, 1, 2, 1, 0]]


def filter(t, ctx):
    c = 0x00EBFF
    m = max(U.R(c), U.G(c), U.B(c))
    col = U.rgb(U.R(c) * 255 // m, U.G(c) * 255 // m, U.B(c) * 255 // m)
    core = U.mix(col, 0xFFFFFF, 90)
    body = U.scale(col, 140)
    w, h = t.w, t.h
    cov = t.cov()
    lit = [[1 if cov[y * w + x] else 0 for x in range(w)] for y in range(h)]
    W2, H2 = w + 4, h + 4
    halo = [0] * (W2 * H2)
    for y in range(-2, h + 2):
        for x in range(-2, w + 2):
            if 0 <= x < w and 0 <= y < h and lit[y][x]:
                continue
            s = 0
            for dy in range(-2, 3):
                for dx in range(-2, 3):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and lit[ny][nx]:
                        k = WI[abs(dx)][dy + 2]
                        if k is not None:
                            s += 255 * WV[k] // 255
            if s:
                halo[(y + 2) * W2 + x + 2] = 63 * s // (s + 63)
    edge = [0] * (w * h)
    inner = [0] * (w * h)
    for y in range(h):
        for x in range(w):
            if not lit[y][x]:
                continue
            e = x == 0 or y == 0 or x == w - 1 or y == h - 1 or not lit[y][x - 1] or not lit[y][x + 1] or \
                not lit[y - 1][x] or not lit[y + 1][x]
            (edge if e else inner)[y * w + x] = 255
    gain = U.Curve.periodic(lambda tm: 170 + U.div255(U.sin8(tm * 6) * 85), 16, 65536, 6)
    t.below.append(U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.cov8_asset(W2, H2, halo)], params={P.K0: col},
                           gain=gain, at=(t.sx - 2, t.sy - 2), name="neon.halo"))
    layers = []
    if any(inner):
        layers.append(U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.cov1_asset(w, h, inner)], params={P.K0: body},
                              at=(t.sx, t.sy), name="neon.body"))
    layers.append(U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.cov1_asset(w, h, edge)], params={P.K0: core},
                          at=(t.sx, t.sy), name="neon.core"))
    t.replace = layers
