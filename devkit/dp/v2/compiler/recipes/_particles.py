"""Particle effects of v1 (effect/snow, confetti, hearts, leaves, petals, fireworks, sparkles, background/stars) as
aliases of the presets of the built-in particle system (ADR-0157 section 7.4, one code path: compiler/particles.py).
The table is shared by the instances of one effect (seed of _util.shared), each wrapping instance shifted by its x."""
from recipes import _util as U

P = U.P


def preset(ctx, name, old_type):
    import particles as PA
    seed, dx = U.shared(ctx, old_type)
    lw = PA.lower({"preset": name}, ctx.w, ctx.h, seed)
    return U.LSpec(P.KIND_PARTICLES, lw.blend, refs=[P.ptab_asset(lw.parts)] + ([lw.sheet] if lw.sheet else []),
                   flags=lw.flags, at=(dx, 0) if lw.flags & P.LF_WRAP else (0, 0), name=ctx.effect, frame_ms=lw.rate)
