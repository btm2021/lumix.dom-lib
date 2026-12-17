// border/lightning 0.1.0: a faint frame (level 1). Every so often a stretch of the edge (random place, `length` px) flashes
// through eight 70 ms steps (levels 7 2 6 3 5 2 3 1) with a shorter branch beside it two levels lower; the whole frame
// goes to level 2 during the strongest steps. The wait to the next flash is gap/2 .. 3 gap/2 ms. Positions come from rand()
// (seed the script: <script seed="7">). draw() runs only when the step changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { ring_len, ring_frame, ring_dashes } from "border/ring";

let W = 192;
let H = 64;
let G = 6;
let t = 2;
let len = 56;
let gp = 3500;
let P = 512;
let wait = 800;          // ms to the next flash
let ft = 0;              // ms since this flash began, -1 = none
let at = 0;              // where the flash is on the perimeter
let lv = 0;              // level of the flash step, 0 = none
let tab: int[8] = [7, 2, 6, 3, 5, 2, 3, 1];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 6 cyan). thick: 1..3 px (default 2). length: flashing
 *  stretch 16..128 px (default 56). gap: average ms between flashes 1000..10000 (default 3500). */
export function setup(w: int, h: int, g: int, thick: int, length: int, gap: int) {
  W = max(16, w);
  H = max(16, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 3);
  len = clamp(length, 16, 128);
  gp = clamp(gap, 1000, 10000);
  P = ring_len(W, H);
  ft = -1;
  wait = 800;
}

/** Counts down to the next flash and steps the current one by dt (ms). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (ft < 0) {
    wait -= d;
    if (wait <= 0) { ft = 0; at = rand(P); wait = gp / 2 + rand(gp); }
  } else {
    ft += d;
    if (ft >= 560) { ft = -1; }
  }
  lv = ft < 0 ? 0 : tab[ft / 70];
}

/** Frame, then the flash and its branch. */
export function paint() {
  ring_frame(W, H, t, G, lv >= 5 ? 2 : 1);
  if (lv > 0) {
    ring_dashes(W, H, t, at, len, P, G, lv);
    ring_dashes(W, H, t, at + len / 3, len / 3, P, G, max(lv - 2, 1));
  }
}
