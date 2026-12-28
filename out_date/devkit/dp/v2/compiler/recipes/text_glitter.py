"""text/glitter -> PARTICLES (ADD, white, triangle envelope, life 120 ms) on lit pixels of the text, following the
text. v1 lights ~10 % of the lit pixels in every 120 ms window at random; here a fixed set (an eighth of the lit
pixels, at most 24), each lit once per ~480 ms."""
from recipes import _util as U

P = U.P


def filter(t, ctx):
    seed = U.ax_seed(ctx.seed, 28)
    cov = t.cov()
    lit = [(x, y) for y in range(t.h) for x in range(t.w) if cov[y * t.w + x]]
    if not lit:
        return
    n = max(4, min(24, len(lit) // 8))
    parts = []
    for i in range(n):
        h = U.deff_hash(seed, i)
        x, y = lit[h % len(lit)]
        period = 360 + (h >> 8) % 240
        parts.append(dict(x0=x << 16, y0=y << 16, phase=(h >> 16) % period, period=period, life=120,
                          color=0xDCFFFFFF, shape=0, env=1))
    t.above.append(U.LSpec(P.KIND_PARTICLES, P.B_ADD, refs=[P.ptab_asset(parts)], at=(t.sx, t.sy), name="glitter"))
