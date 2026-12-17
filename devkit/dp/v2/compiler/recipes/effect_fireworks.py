"""effect/fireworks -> the particle preset 'fireworks' (ADR-0157 section 7.4)."""
from recipes import _particles as PP


def build(ctx):
    return [PP.preset(ctx, "fireworks", 18)]
