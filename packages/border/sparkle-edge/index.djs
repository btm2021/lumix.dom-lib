// border/sparkle-edge 0.1.0: stars twinkling along the edge of the canvas. Each star rises and falls in brightness
// (triangle, levels 0..7 of border/ring glow), then jumps to a new place on the perimeter. A faint frame (level 1)
// is always drawn. Positions come from rand() (seed the script: <script seed="7">). Canvas opaque: put it under the content.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
import { glow, ring_len, ring_frame, ring_xy } from "border/ring";

let W = 192;
let H = 64;
let G = 0;
let sz = 2;
let N = 20;
let per = 1600;
let P = 512;
let px: int[32];         // star top left corners
let py: int[32];
let age: int[32];
let life: int[32];
let lv: int[32];

function reseed(i: int) {
  let p = rand(P);
  px[i] = ring_xy(W, H, sz, p, false);
  py[i] = ring_xy(W, H, sz, p, true);
  life[i] = per / 2 + rand(per);
  age[i] = 0;
}

/** w, h: canvas size (cv.w, cv.h). g: border/ring Glow. count: stars 4..32 (default 20). size: 1..3 px (default 2).
 *  period: average life of a star in ms 400..6000 (default 1600). */
export function setup(w: int, h: int, g: int, count: int, size: int, period: int) {
  W = max(8, w);
  H = max(8, h);
  G = clamp(g, 0, 7);
  N = clamp(count, 4, 32);
  sz = clamp(size, 1, 3);
  per = clamp(period, 400, 6000);
  P = ring_len(W, H);
  let i = 0;
  while (i < N) {
    reseed(i);
    age[i] = rand(life[i]);
    i++;
  }
}

/** Ages every star by dt (ms) and works out its level. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < N) {
    age[i] += d;
    if (age[i] >= life[i]) { reseed(i); }
    let q = age[i] * 14 / life[i];
    lv[i] = q <= 7 ? q : 14 - q;
    i++;
  }
}

/** Faint frame, then every star that is lit. */
export function paint() {
  ring_frame(W, H, 1, G, 1);
  let i = 0;
  while (i < N) {
    if (lv[i] > 1) { fill(px[i], py[i], sz, sz, glow(G, lv[i])); }
    i++;
  }
}
