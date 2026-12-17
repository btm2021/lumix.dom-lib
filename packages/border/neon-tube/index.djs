// border/neon-tube 0.1.0: a neon tube frame (3 px: core + halo) that glows steadily and flickers softly for 0.8 s at the
// start of every cycle. Levels from the table below, 100 ms apart; the rest of the cycle is the steady level 7.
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
let G = 5;
let per = 7000;
let tm = 0;
let lv = 7;
let tab: int[8] = [7, 4, 7, 3, 7, 5, 2, 6];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 5 pink). period: ms between flickers 2000..20000 (default 7000). */
export function setup(w: int, h: int, g: int, period: int) {
  W = max(12, w);
  H = max(12, h);
  G = clamp(g, 0, 7);
  per = clamp(period, 2000, 20000);
}

/** Advances the clock by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  lv = tm < 800 ? tab[tm / 100] : 7;
}

/** The tube at the current level. */
export function paint() {
  neon(lv);
}
