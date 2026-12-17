// border/corner-hop 0.1.0: four L-shaped corner brackets; the lit one (level 7) hops to the next corner clockwise every
// period and each corner then fades one level per period/8 ms down to level 1. A faint 1 px frame joins them.
// draw() runs only when a level changes. Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_frame } from "border/ring";

let W = 192;
let H = 64;
let G = 1;
let arm = 12;
let t = 2;
let per = 800;
let tm = 0;
let dtm = 0;
let a = 0;               // the lit corner: 0 top left, 1 top right, 2 bottom right, 3 bottom left
let lc: int[4] = [7, 1, 1, 1];

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow (default 1 red). arm: length of each arm 4..24 px (default 12).
 *  thick: 1..3 px (default 2). period: ms between hops 300..3000 (default 800). */
export function setup(w: int, h: int, g: int, armv: int, thick: int, period: int) {
  W = max(24, w);
  H = max(24, h);
  G = clamp(g, 0, 7);
  arm = clamp(armv, 4, 24);
  t = clamp(thick, 1, 3);
  per = clamp(period, 300, 3000);
}

/** Advances the clock by dt (ms): hops and fades. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  tm += d;
  while (tm >= per) {
    tm -= per;
    a = (a + 1) % 4;
    lc[a] = 7;
  }
  dtm += d;
  let dec = per / 8;
  while (dtm >= dec) {
    dtm -= dec;
    let i = 0;
    while (i < 4) {
      if (lc[i] > 1 && i != a) { lc[i]--; }
      i++;
    }
  }
}

/** Faint frame, then the four brackets. */
export function paint() {
  ring_frame(W, H, 1, G, 1);
  fill(0, 0, arm, t, glow(G, lc[0]));
  fill(0, t, t, arm - t, glow(G, lc[0]));
  fill(W - arm, 0, arm, t, glow(G, lc[1]));
  fill(W - t, t, t, arm - t, glow(G, lc[1]));
  fill(W - arm, H - t, arm, t, glow(G, lc[2]));
  fill(W - t, H - arm, t, arm - t, glow(G, lc[2]));
  fill(0, H - t, arm, t, glow(G, lc[3]));
  fill(0, H - arm, t, arm - t, glow(G, lc[3]));
}
