// border/cathedral 0.1.0: Rows of pointed arches with paired clerestory lights opening overhead.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 6400;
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

// Triangle envelope, from 0 to 24 and back over a complete cycle.
function wave(offset: int): int {
  return 24 - abs((phase + offset) % 48 - 24);
}

export function paint() {
  if (W < 64 || H < 32) { return; }
  posts(0, 0, 2, H, glow(B, 4));
  rails(0, 0, W, 1, glow(A, 5));
  let n = min(20, W / 16);
  for (i in 0..20) {
    if (i >= n) { break; }
    let x = (W - 16 * n) / 2 + i * 16;
    rails(x, 5, 2, 4, glow(B, 5));
    rails(x + 2, 3, 2, 3, glow(B, 6));
    rails(x + 4, 1, 3, 3, glow(A, 5));
    rails(x + 7, 0, 2, 2, glow(A, 7));
    rails(x + 9, 1, 3, 3, glow(A, 5));
    rails(x + 12, 3, 2, 3, glow(B, 6));
    rails(x + 14, 5, 2, 4, glow(B, 5));
    let rise = wave((i % 3) * 16) / 6;
    rails(x + 7, 7 - rise, 2, 1 + rise, glow(A, 3 + rise));
  }
}
