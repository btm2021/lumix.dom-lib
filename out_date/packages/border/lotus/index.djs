// border/lotus 0.1.0: Two reflected lotuses unfurling along a floating line of lily pads.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 7000;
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
  posts(0, 1, 2, H - 2, glow(B, 4));
  rails(1, 1, W - 2, 1, glow(A, 4));
  let m = W / 2;
  let p = wave(0);
  // The outer petals tip away from the axis faster than the inner ones.
  for (i in 0..4) {
    let d = muldiv(12 + p, i, 9);
    four(m - 7 - d, 1 + i, 5, 2, glow(A, 4 + i));
  }
  for (j in 0..5) {
    let d = muldiv(9 + p, j, 21);
    four(m - 5 - d, j * 2, 4, 2, glow(A, 7 - j / 2));
    four(m - 5 - d, j * 2, 1, 2, glow(B, 6));
  }
  rails(m - 3, 3, 6, 5, glow(B, att(8)));
  rails(m - 2, 2, 4, 8, glow(B, 7));
  rails(m - 1, 8, 2, 4, #ffe9a1);
  four(W / 10, 2 + wave(24) / 9, 7, 2, glow(B, 5));
  four(W / 10 + 1, 3 + wave(24) / 9, 5, 2, glow(A, 6));
}
