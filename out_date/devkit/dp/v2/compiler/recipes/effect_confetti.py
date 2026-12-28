"""effect/confetti -> the particle preset 'confetti' (ADR-0157 section 7.4)."""
from recipes import _particles as PP


def build(ctx):
    return [PP.preset(ctx, "confetti", 17)]
