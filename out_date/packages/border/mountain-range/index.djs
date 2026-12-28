// border/mountain-range 0.1.0: A sunrise between layered peaks with glowing sky bands.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 8500;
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

// Left and right, reflected about the vertical centreline.
function posts(x: int, y: int, w: int, h: int, c: color) {
  fill(x, y, w, h, c);
  fill(W - x - w, y, w, h, c);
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
  posts(0, 0, 1, H, glow(A, 5));
  fill(0, 0, W, 1, glow(B, 6));
  let m = W / 2;
  let y = H - 8 - wave(0) / 3;
  fill(m - 3, y, 6, 8, #ff9333);
  fill(m - 5, y + 2, 10, 4, #ffd266);
  fill(m - 3, y + 1, 6, 5, #ffedab);
  let n = min(80, W / 3);
  for (i in 0..80) {
    if (i >= n) { break; }
    let x = muldiv(W, i, n);
    let w = muldiv(W, i + 1, n) - x;
    let back = 11 - abs(abs(i - n / 2) % 14 - 7);
    let near = 6 - abs((i + 3) % 8 - 4);
    fill(x, H - back, w, back, glow(B, 4));
    fill(x, H - back, w, 1, glow(A, att(0)));
    fill(x, H - near, w, near, glow(A, 3));
  }
  posts(5, 2, W / 5, 2, glow(A, att(0)));
  posts(W / 4, 3, W / 10, 1, glow(B, 6));
}
