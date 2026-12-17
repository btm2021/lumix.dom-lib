"""text/wave-text -> per-column y displacement (COLOFF) of the text layer from a 256-entry sine table already scaled
to the v1 amplitude (clamp(h / 16, 1, 2) px, rounded like v1); phase K5 moves 9/256 entry per ms, step K7 = 1800
(v1: sin(x * 1800 + t * 9 + seed), x in the instance box)."""
from recipes import _util as U

P = U.P


def filter(t, ctx):
    amp = max(1, min(2, ctx.h // 16))
    t.wave = P.wave_asset([(U.sin_q15(i * 256) * amp + 16384) >> 15 for i in range(256)])
    t.flags |= P.LF_COLOFF
    seed = U.ax_seed(ctx.seed, 32)
    t.params.update({P.K6: 256, P.K7: 1800})
    t.curves[P.K5] = U.Curve.linear(((seed & 0xFFFF) >> 8) + t.ox * 1800 // 256, 9, 256)
