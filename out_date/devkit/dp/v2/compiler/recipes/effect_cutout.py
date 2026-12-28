"""effect/cutout -> no effect code at all: the picture (input 0, RGB) with its alpha (input 1, MASK8) as one
premultiplied 6-bit picture with 8-bit alpha (RGB6A8, a picture asset). Moves and fades are the element's."""
from recipes import _util as U

P = U.P


def build(ctx):
    if 0 not in ctx.inputs:
        return []
    _, w, h, pix = ctx.inputs[0]
    r, g, b = pix[:w * h], pix[w * h:2 * w * h], pix[2 * w * h:3 * w * h]
    a = list(ctx.inputs[1][3]) if 1 in ctx.inputs else [255] * (w * h)
    return [U.LSpec(P.KIND_SPRITE, P.B_OVER, refs=[P.rgb6_asset(w, h, list(r), list(g), list(b), a=a)], cls="photo",
                    name="cutout")]
