// border/bow-tie 0.1.0: Twin bows with folding loops and loose ribbon tails.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 5500;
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

export function paint() {
  if (W < 64 || H < 32) { return; }
  rails(0, 2, W, 2, glow(A, 4));
  posts(0, 0, 2, H, glow(A, 4));
  four(0, 0, 6, 6, glow(B, 5));
  four(2, 2, 2, 2, glow(A, 7));
  let mid = W / 2;
  let f = wave(0) / 8;
  for (j in 0..4) {
    let x = mid - 4 - 2 * j;
    let d = j * (f + 1) / 4;
    four(x, 3 - d, 2, 2 + 2 * d, glow(A, 7 - j % 2));
    four(x, 5 + j, 2 + f, 1, glow(B, 6 - j / 2));
  }
  rails(mid - 2, 2, 4, 4, glow(B, 7));
  rails(mid - 1, 2, 2, 2, #fff1ca);
}
