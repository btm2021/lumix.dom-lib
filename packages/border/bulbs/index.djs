// border/bulbs 0.1.0: round bulbs along the edge of the canvas. Bulb i has the colour pal[(i + k) % 4] of the chosen
// palette; k steps every period so the colours run along the frame. A bulb is s x s px with its four corners cut (two
// fills). A 1 px wire (dim green) joins them. Bulb positions are made once (border/ring ring_xy). draw() runs only when
// k steps. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len, ring_frame, ring_xy } from "border/ring";

const MAXB = 96;

/** Palettes of the bulbs. */
export enum Pal { festive, warm, cool, candy }

// 4 palettes x 4 glow colours (Glow: 0 gold, 1 red, 2 green, 3 blue, 4 white, 5 pink, 6 cyan, 7 orange)
let pal: int[16] = [1, 2, 0, 3,   0, 7, 1, 5,   3, 6, 4, 2,   5, 6, 4, 0];

let W = 192;
let H = 64;
let ps = 0;
let sz = 3;
let nb = 51;
let per = 600;
let tm = 0;
let k = 0;
let bx: int[96];         // bulb top left corners (made once)
let by: int[96];

/** w, h: canvas size (cv.w, cv.h). pal: Pal (default 0 festive). size: bulb 3..5 px (default 3). gap: spacing along the
 *  edge 6..24 px (default 10; at most 96 bulbs). period: ms per colour step 150..3000 (default 600). */
export function setup(w: int, h: int, palv: int, size: int, gap: int, period: int) {
  W = max(16, w);
  H = max(16, h);
  ps = clamp(palv, 0, 3);
  sz = clamp(size, 3, 5);
  per = clamp(period, 150, 3000);
  let P = ring_len(W, H);
  let gp = max(clamp(gap, 6, 24), (P + MAXB - 1) / MAXB);
  nb = P / gp;
  let i = 0;
  while (i < nb) {
    bx[i] = ring_xy(W, H, sz, i * gp, false);
    by[i] = ring_xy(W, H, sz, i * gp, true);
    i++;
  }
}

/** Advances the clock by dt (ms); the colours move one bulb per period. */
export function step(dt: time) {
  tm += clamp(int(dt), 0, 100);
  while (tm >= per) { tm -= per; k = (k + 1) % 4; }
}

/** Wire, then every bulb. */
export function paint() {
  ring_frame(W, H, 1, 2, 1);
  let i = 0;
  while (i < nb) {
    let c = pal[ps * 4 + (i + k) % 4];
    fill(bx[i] + 1, by[i], sz - 2, sz, glow(c, 7));
    fill(bx[i], by[i] + 1, sz, sz - 2, glow(c, 7));
    i++;
  }
}
