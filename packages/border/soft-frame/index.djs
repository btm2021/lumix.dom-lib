// border/soft-frame 0.1.0: a soft frame of four nested 1 px lines (levels 3 7 4 2, + or - 1 breathing) with rounded
// corners: each line stops r px before the corner and a diagonal joins the ends (inner lines get a smaller radius,
// concentric). draw() runs only when the breathing step changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

let W = 192;
let H = 64;
let G = 0;
let rad = 4;
let per = 5000;
let tm = 0;
let b = 0;               // breathing -1, 0, +1
let base: int[4] = [3, 7, 4, 2];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 0 gold). rad: corner radius 1..8 px (default 4).
 *  period: ms per breath 2000..12000 (default 5000). */
export function setup(w: int, h: int, g: int, radv: int, period: int) {
  W = max(24, w);
  H = max(24, h);
  G = clamp(g, 0, 7);
  rad = clamp(radv, 1, 8);
  per = clamp(period, 2000, 12000);
}

/** Advances the clock by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let q = tm * 4 / per;                              // 0..3
  b = q == 0 ? 0 : (q == 1 ? 1 : (q == 2 ? 0 : -1));
}

// one line inset d px, corner radius r, level l
function round_at(d: int, r: int, l: int) {
  let w = W - 2 * d;
  let h = H - 2 * d;
  fill(d + r, d, w - 2 * r, 1, glow(G, l));
  fill(d + r, d + h - 1, w - 2 * r, 1, glow(G, l));
  fill(d, d + r, 1, h - 2 * r, glow(G, l));
  fill(d + w - 1, d + r, 1, h - 2 * r, glow(G, l));
  let i = 0;
  while (i < r) {
    fill(d + i, d + r - 1 - i, 1, 1, glow(G, l));
    fill(d + w - 1 - i, d + r - 1 - i, 1, 1, glow(G, l));
    fill(d + i, d + h - r + i, 1, 1, glow(G, l));
    fill(d + w - 1 - i, d + h - r + i, 1, 1, glow(G, l));
    i++;
  }
}

/** The four lines. */
export function paint() {
  let d = 0;
  while (d < 4) {
    round_at(d, max(rad - d, 0), clamp(base[d] + b, 1, 7));
    d++;
  }
}
