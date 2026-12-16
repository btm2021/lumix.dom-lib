// border/corners 0.1.0: glowing corner brackets: an L of arm `arm` px in each corner of the canvas, pulsing all
// together or lighting up one after the other (clockwise). Levels 0..7 of a border/ring glow. Draws only the
// brackets (black when off); a canvas is opaque (black inside): put it under the content. draw() runs only when a
// level changes. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow } from "border/ring";

/** all corners pulse together, or one after the other. */
export enum Corners { pulse, chase }

let W = 192;
let H = 64;
let G = 0;
let t = 2;
let arm = 12;
let mode = 0;
let per = 1200;
let tm = 0;
let l0 = 7;              // levels of the four corners: top left, top right, bottom right, bottom left
let l1 = 7;
let l2 = 7;
let l3 = 7;

// triangle wave 1..7 at time q (0..per - 1)
function tri(q: int): int {
  let s = q * 12 / per;
  return 1 + (s <= 6 ? s : 12 - s);
}

/**
 * w, h: canvas size (cv.w, cv.h). g: glow, border/ring Glow (default 0 gold). thick: 1..4 px (default 2).
 * armv: arm length 3..64 px (default 12). modev: Corners (0 pulse, 1 chase; default 0). period: ms per cycle
 * 200..10000 (default 1200).
 */
export function setup(w: int, h: int, g: int, thick: int, armv: int, modev: int, period: int) {
  W = max(4, w);
  H = max(4, h);
  G = clamp(g, 0, 7);
  t = clamp(thick, 1, 4);
  arm = clamp(armv, 3, min(64, min(W, H)));
  mode = clamp(modev, 0, 1);
  per = clamp(period, 200, 10000);
}

/** Advances the clock by dt (ms) and works out the four levels. */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  if (mode == 0) {
    l0 = tri(tm);
    l1 = l0;
    l2 = l0;
    l3 = l0;
  } else {
    l0 = tri(tm);
    l1 = tri((tm + per * 3 / 4) % per);
    l2 = tri((tm + per / 2) % per);
    l3 = tri((tm + per / 4) % per);
  }
}

/** Draws the four brackets. */
export function paint() {
  fill(0, 0, arm, t, glow(G, l0));
  fill(0, t, t, arm - t, glow(G, l0));
  fill(W - arm, 0, arm, t, glow(G, l1));
  fill(W - t, t, t, arm - t, glow(G, l1));
  fill(W - arm, H - t, arm, t, glow(G, l2));
  fill(W - t, H - arm, t, arm - t, glow(G, l2));
  fill(0, H - t, arm, t, glow(G, l3));
  fill(0, H - arm, t, arm - t, glow(G, l3));
}
