"""Border effects of v1 (du_border, width wd, clockwise perimeter coordinate s) as four strip layers (top, bottom,
left, right) of the box, so the maps stay small: map(x, y) -> s, d (distance from the edge)."""
from recipes import _util as U

P = U.P


def strips(ctx, wd):
    """-> list of (box (local to the instance), [(s, d) per pixel], w, h)"""
    ow, oh = ctx.w, ctx.h
    wd = min(max(wd, 1), (min(ow, oh) + 1) // 2)
    per0 = max(2 * (ow + oh) - 4, 1)
    out = []
    for (bx0, by0, bx1, by1) in ((0, 0, ow, wd), (0, oh - wd, ow, oh), (0, wd, wd, oh - wd), (ow - wd, wd, ow, oh - wd)):
        if bx1 <= bx0 or by1 <= by0:
            continue
        cells = []
        for y in range(by0, by1):
            for x in range(bx0, bx1):
                dt, db, dl, dr = y, oh - 1 - y, x, ow - 1 - x
                m = min(dl, dr, dt, db)
                if dt == m:
                    s = x
                elif dr == m:
                    s = ow - 1 + y
                elif db == m:
                    s = ow - 1 + oh - 1 + (ow - 1 - x)
                else:
                    s = 2 * (ow - 1) + oh - 1 + (oh - 1 - y)
                cells.append((s % per0, min(m, wd - 1)))
        out.append(((bx0, by0, bx1, by1), cells, bx1 - bx0, by1 - by0))
    return out, per0, wd
