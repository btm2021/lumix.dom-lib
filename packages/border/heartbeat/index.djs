// border/heartbeat 0.1.0: the frame beats lub-dub: a table of 14 brightness levels spread over one period, then a rest
// at level 1; the frame is 1 px thicker while it is at level 6 or more. draw() runs only when the level changes.
// Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_frame } from "border/ring";

let W = 192;
let H = 64;
let G = 1;
let t = 2;
let per = 1400;
let tm = 0;
let lv = 1;
let th = 2;
let tab: int[14] = [3, 6, 7, 5, 3, 5, 6, 4, 2, 1, 1, 1, 1, 1];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 1 red). thick: resting thickness 1..3 px (default 2).
 *  period: ms per beat 700..4000 (default 1400). */
export function setup(w: int, h: int, g: int, thick: int, period: int) {
  W = max(12, w);
  H = max(12, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  per = clamp(period, 700, 4000);
}

/** Advances the clock by dt (ms) and works out the level. */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  lv = tab[tm * 14 / per];
  th = lv >= 6 ? t + 1 : t;
}

/** The frame at the current level. */
export function paint() {
  ring_frame(W, H, th, G, lv);
}
