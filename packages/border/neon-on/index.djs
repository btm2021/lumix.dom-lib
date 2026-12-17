// border/neon-on 0.1.0: a neon tube frame (3 px: core + halo) that starts up like a real tube: dark for 0.6 s, stutters
// for 1.2 s (table below, 120 ms per entry), glows steadily, fades out in three 0.5 s steps, repeats every period.
// draw() runs only when the level changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

/** One frame line of thickness t, inset d px, glow g at level l: four fills. */
function frame_at(d: int, t: int, g: int, l: int) {
  let w = W - 2 * d;
  let h = H - 2 * d;
  fill(d, d, w, t, glow(g, l));
  fill(d, d + h - t, w, t, glow(g, l));
  fill(d, d + t, t, h - 2 * t, glow(g, l));
  fill(d + w - t, d + t, t, h - 2 * t, glow(g, l));
}

/** A neon tube: bright core at level l, a halo of level l - 3 on both sides (3 px wide). */
function neon(l: int) {
  if (l > 0) {
    let h = max(l - 3, 0);
    frame_at(0, 1, G, h);
    frame_at(1, 1, G, l);
    frame_at(2, 1, G, h);
  }
}

let W = 192;
let H = 64;
let G = 6;
let per = 9000;
let tm = 0;
let lv = 0;
let ig: int[10] = [0, 4, 0, 2, 6, 3, 7, 5, 7, 7];
let fade: int[3] = [5, 3, 1];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 6 cyan). period: ms per cycle 4000..30000 (default 9000). */
export function setup(w: int, h: int, g: int, period: int) {
  W = max(12, w);
  H = max(12, h);
  G = clamp(g, 0, 7);
  per = clamp(period, 4000, 30000);
}

/** Advances the clock by dt (ms) and works out the level. */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  if (tm < 600) { lv = 0; }
  else if (tm < 1800) { lv = ig[(tm - 600) / 120]; }
  else if (tm < per - 1500) { lv = 7; }
  else { lv = fade[(tm - per + 1500) / 500]; }
}

/** The tube at the current level. */
export function paint() {
  neon(lv);
}
