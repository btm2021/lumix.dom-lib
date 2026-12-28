// border/breathe 0.1.0: the frame breathes: thickness goes 1..tmax px and brightness level 1..7, up and down (triangle,
// 7 steps each way). draw() runs only when a step changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_frame } from "border/ring";

let W = 192;
let H = 64;
let G = 3;
let tmax = 3;
let per = 4000;
let tm = 0;
let bl = 1;              // level
let bt = 1;              // thickness

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 3 blue). tmax: largest thickness 2..5 px (default 3).
 *  period: ms per breath 1500..12000 (default 4000). */
export function setup(w: int, h: int, g: int, tmax_: int, period: int) {
  W = max(12, w);
  H = max(12, h);
  G = clamp(g, 0, 7);
  tmax = clamp(tmax_, 2, 5);
  per = clamp(period, 1500, 12000);
}

/** Advances the clock by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let ph = tm * 2 < per ? tm * 14 / per : (per - tm) * 14 / per;      // 0..7
  bl = max(ph, 1);
  bt = 1 + ph * (tmax - 1) / 7;
}

/** The frame at the current thickness and level. */
export function paint() {
  ring_frame(W, H, bt, G, bl);
}
