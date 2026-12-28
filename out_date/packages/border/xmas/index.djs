// border/xmas 0.1.0: Christmas garlands. The top and bottom edges carry a wire that swags down 4 px in every span
// (parabola, drawn in 4 px columns); three bulbs (3 x 3 px) hang from each swag at 1/4, 1/2, 3/4 of it, in the colours
// of the chosen palette. Bulbs are bright (level 7) or dim (level 3) in a pattern of two on, two off that moves one bulb every period (4 phases).
// The sides are plain wire. draw() runs only when the phase changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

/** Palettes of the bulbs. */
export enum Pal { festive, warm, cool, candy }

// 4 palettes x 4 glow colours (Glow: 0 gold, 1 red, 2 green, 3 blue, 4 white, 5 pink, 6 cyan, 7 orange)
let pal: int[16] = [1, 2, 0, 3,   0, 7, 1, 5,   3, 6, 4, 2,   5, 6, 4, 0];

const DEP = 4;

let W = 192;
let H = 64;
let ps = 0;
let sp = 24;
let per = 500;
let tm = 0;
let ph = 0;

/** w, h: canvas size (cv.w, cv.h). pal: Pal (default 0 festive). span: width of one swag 16..48 px (default 24).
 *  period: ms between twinkle phases 200..2000 (default 500). */
export function setup(w: int, h: int, palv: int, span: int, period: int) {
  W = max(32, w);
  H = max(24, h);
  ps = clamp(palv, 0, 3);
  sp = clamp(span, 16, 48);
  per = clamp(period, 200, 2000);
}

/** Advances the clock by dt (ms). */
export function step(dt: time) {
  tm += clamp(int(dt), 0, 100);
  while (tm >= per) { tm -= per; ph = (ph + 1) % 4; }
}

// how far the wire has swagged at x (0 at the span ends, DEP in the middle)
function sag(x: int): int {
  let u = x % sp;
  return 4 * DEP * u * (sp - u) / (sp * sp);
}

/** Wire (top, bottom, sides) and the bulbs. */
export function paint() {
  fill(0, 0, 1, H, glow(2, 4));
  fill(W - 1, 0, 1, H, glow(2, 4));
  let x = 0;
  while (x < W) {
    let y = sag(x + 2);
    fill(x, y, min(4, W - x), 1, glow(2, 4));
    fill(x, H - 1 - y, min(4, W - x), 1, glow(2, 4));
    x += 4;
  }
  let s = 0;
  while (s * sp + sp <= W) {
    let j = 1;
    while (j <= 3) {
      let cx = s * sp + j * sp / 4;
      let y = sag(cx);
      let n = s * 3 + j;
      let lit = (n + ph) % 4 < 2 ? 7 : 3;
      let c = pal[ps * 4 + n % 4];
      fill(cx - 1, y + 1, 3, 3, glow(c, lit));
      fill(cx - 1, H - 4 - y, 3, 3, glow(c, lit));
      j++;
    }
    s++;
  }
}
