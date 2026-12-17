// border/art-deco 0.1.0: Stepped Deco corners, fluted pillars and a breathing central jewel.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 5200;
let elapsed = 0;
let phase = 0;

export function setup(w: int, h: int, theme: int, period: int) {
  W = w;
  H = h;
  let pair = clamp(theme, 0, 7);
  A = primary[pair];
  B = accent[pair];
  cycle = clamp(period, 2800, 12000);
  elapsed = 0;
  phase = 0;
}

// Quantise time, not position: avoid a redraw between visible changes.
export function step(dt: time) {
  elapsed = (elapsed + clamp(int(dt), 0, 100)) % cycle;
  phase = muldiv(elapsed, 48, cycle);
}

// Top and bottom, reflected about the horizontal centreline.
function rails(x: int, y: int, w: int, h: int, c: color) {
  fill(x, y, w, h, c);
  fill(x, H - y - h, w, h, c);
}

// Left and right, reflected about the vertical centreline.
function posts(x: int, y: int, w: int, h: int, c: color) {
  fill(x, y, w, h, c);
  fill(W - x - w, y, w, h, c);
}

// Express a detail once in the upper left; mirror into the other corners.
function four(x: int, y: int, w: int, h: int, c: color) {
  fill(x, y, w, h, c);
  fill(W - x - w, y, w, h, c);
  fill(x, H - y - h, w, h, c);
  fill(W - x - w, H - y - h, w, h, c);
}

// Triangle envelope, from 0 to 24 and back over a complete cycle.
function wave(offset: int): int {
  return 24 - abs((phase + offset) % 48 - 24);
}

// Each accent has a five-step highlight with a staggered onset.
function att(offset: int): int {
  return 3 + (wave(offset) + 3) / 6;
}

export function paint() {
  if (W < 64 || H < 32) { return; }
  rails(13, 0, W - 26, 1, glow(A, 5));
  posts(0, 13, 1, H - 26, glow(A, 5));
  for (j in 0..3) {
    let d = j * 3;
    let t = 13 - d;
    let c = glow(A, att(6 * j));
    four(d, t, 2, 6, c);
    four(t, d, 6, 2, c);
    four(d + 1, t - 2, 3, 2, c);
    four(t - 2, d + 1, 2, 3, c);
  }
  let mid = W / 2;
  let size = 2 + wave(0) / 8;
  rails(mid - 12, 2, 24, 1, glow(B, 5));
  for (k in 0..5) {
    let r = max(1, size - k);
    rails(mid - r, 1 + k, 2 * r, 1, glow(A, 7 - k / 2));
  }
  rails(mid - 1, 1, 2, 2, #fff4cb);
}
