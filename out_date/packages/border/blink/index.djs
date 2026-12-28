// border/blink 0.1.0: the edge of the canvas blinking, pulsing, or blinking top/bottom against left/right.
// Draws ONLY the frame pixels (black when off, so the tree runtime and the card show the same picture); a canvas is
// opaque (black inside): put it under the content. draw() runs only when the level changes.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

/** on/off blink, smooth pulse (8 levels), or the two pairs of edges in turn. */
export enum Blink { blink, pulse, alternate }

let W = 192;
let H = 64;
let t = 2;
let G = 0;
let mode = 0;
let per = 1000;
let duty = 50;
let tm = 0;
let lv = 7;              // level of the frame (alternate: of top/bottom; left/right is 7 - lv)

/**
 * w, h: canvas size (cv.w, cv.h). g: glow, border/ring Glow (default 0 gold). thick: 1..4 px (default 2).
 * modev: Blink (0 blink, 1 pulse, 2 alternate; default 0). period: ms per cycle 100..10000 (default 1000).
 * dutyv: % of the cycle the frame is on (blink, alternate), 5..95 (default 50).
 */
export function setup(w: int, h: int, g: int, thick: int, modev: int, period: int, dutyv: int) {
  W = max(2, w);
  H = max(2, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 4);
  mode = clamp(modev, 0, 2);
  per = clamp(period, 100, 10000);
  duty = clamp(dutyv, 5, 95);
}

/** Advances the clock by dt (ms) and works out the level. */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  if (mode == 1) {
    let q = tm * 14 / per;                           // 0..13: up 0..7, down 7..1
    lv = q <= 7 ? q : 14 - q;
  } else {
    lv = tm * 100 < duty * per ? 7 : 0;
  }
}

/** Draws the frame at its level (alternate: top/bottom at the level, left/right at the other one). */
export function paint() {
  fill(0, 0, W, t, glow(G, lv));
  fill(0, H - t, W, t, glow(G, lv));
  let s = mode == 2 ? 7 - lv : lv;
  fill(0, t, t, H - 2 * t, glow(G, s));
  fill(W - t, t, t, H - 2 * t, glow(G, s));
}
