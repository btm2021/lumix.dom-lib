"""background/plasma -> NOISE-SUM with v1's four sine fields split over the two textures:
A (256x64) = column term + radial term (rings around the centre, v1: sin(d * 1800)), B (64x64) = row term + diagonal
term; idx = (A + B) = v1's sum / 4 through v1's cyclic purple/pink/orange/cyan palette (256 entries = one turn of
v1's 1021-entry table). Motion: A slides like v1's column phase (+6/ms, the ring centre drifts with it; v1 sways it
+-16 px), B like v1's row (+5/ms) and diagonal (-4/ms) phases. Periods rounded to the textures (46.8 -> 51.2 px,
31.2 -> 32, 65.5 -> 64); v1's expanding rings are static rings here."""
import math

from recipes import _util as U

P = U.P


def build(ctx):
    seed = U.ax_seed(ctx.seed, 4)
    ph = seed & 0xFFFF
    AW, AH, BW, BH = 256, 64, 64, 64
    cx0 = ctx.w // 2 - U.sin8(0) // 8  # v1's ring centre at t = 0
    cxA = 128
    A, Bt = [], []
    for y in range(AH):
        for x in range(AW):
            d = math.isqrt((x - cxA) ** 2 + (y - ctx.h // 2) ** 2)
            A.append((U.sin8(x * 1280 + ph) + U.sin8(d * 1800)) // 4)
    for y in range(BH):
        for x in range(BW):
            Bt.append((U.sin8(y * 2048) + U.sin8((x + y) * 1024 + ph)) // 4)
    cols = [0x280078, 0xDC008C, 0xFF9600, 0x00B4DC]
    pal = [U.pal_at(cols, i * 256) for i in range(256)]
    # texture x of screen x: x + K0 (A), x + K2 (B); y + K3 (B). Phases per ms: column +6/1280 px, row +5/2048 px,
    # diagonal -4/1024 px (= K2 + K3)
    return [U.LSpec(P.KIND_NOISE, P.B_COPY, refs=[P.idx8_asset(AW, AH, A), P.idx8_asset(BW, BH, Bt), P.pal_asset(pal)],
                    curves={P.K0: U.Curve.linear(cxA - cx0, 6, 1280), P.K3: U.Curve.linear(0, 5, 2048),
                            P.K2: U.Curve.linear(0, -4 * 2 - 5, 2048)},
                    name="plasma")]
