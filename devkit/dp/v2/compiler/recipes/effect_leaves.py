"""effect/leaves -> the particle preset 'leaves' (ADR-0157 section 7.4)."""
from recipes import _particles as PP


def build(ctx):
    return [PP.preset(ctx, "leaves", 14)]
