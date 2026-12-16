// border/lights 0.1.0: marquee bulbs around the edge of the canvas; every third bulb is lit and the pattern steps
// along (chasing lights). Bulbs are s x s px squares every `gap` px of the perimeter (border/ring coordinate), the
// unlit ones dim. Draws only the bulbs; a canvas is opaque (black inside): put it under the content.
// draw() runs only when the pattern steps.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len, ring_xy } from "border/ring";

const MAXB = 128;

let W = 192;
let H = 64;
let G = 0;
let sz = 2;
let nb = 64;
let gp = 8;
let per = 150;
let tm = 0;
let k = 0;               // pattern step 0..2 (signed direction folded in)
let dir = 1;
let bx: int[128];        // bulb top left corners (made once)
let by: int[128];

/**
 * w, h: canvas size (cv.w, cv.h). g: glow, border/ring Glow (default 0 gold). size: bulb size 1..4 px (default 2).
 * gap: bulb spacing along the edge 4..32 px (default 8; at most 128 bulbs). period: ms per step 40..2000
 * (default 150). reverse: run anticlockwise.
 */
export function setup(w: int, h: int, g: int, size: int, gap: int, period: int, reverse: bool) {
  W = max(4, w);
  H = max(4, h);
  G = clamp(g, 0, 7);
  sz = clamp(size, 1, 4);
  per = clamp(period, 40, 2000);
  dir = reverse ? 2 : 1;
  let P = ring_len(W, H);
  gp = max(clamp(gap, 4, 32), (P + MAXB - 1) / MAXB);
  nb = P / gp;
  let i = 0;
  while (i < nb) {
    bx[i] = ring_xy(W, H, sz, i * gp, false);
    by[i] = ring_xy(W, H, sz, i * gp, true);
    i++;
  }
}

/** Advances the clock by dt (ms); the pattern moves one bulb per period. */
export function step(dt: time) {
  tm += clamp(int(dt), 0, 100);
  while (tm >= per) { tm -= per; k = (k + dir) % 3; }
}

/** Draws every bulb, lit (level 7) or dim (level 1). */
export function paint() {
  let i = 0;
  while (i < nb) {
    fill(bx[i], by[i], sz, sz, glow(G, (i + 3 - k) % 3 == 0 ? 7 : 1));
    i++;
  }
}
