"""background/stars -> an opaque sky fill (1x1 INDEXED, rgb(0,0,10)) + the particle preset 'stars' (ADR-0157
section 7.4)."""
from recipes import _particles as PP
from recipes import _util as U

P = U.P


def build(ctx):
    sky = U.LSpec(P.KIND_INDEXED, P.B_COPY, refs=[P.idx8_asset(1, 1, [0]), P.pal_asset([U.rgb(0, 0, 10)])],
                  flags=P.LF_WRAP, params={P.K0: 1}, name="stars.sky")
    sp = PP.preset(ctx, "stars", 3)
    sp.name = "stars"
    return [sky, sp]
