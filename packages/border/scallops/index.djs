// border/scallops 0.1.0: A seaside scalloped valance rippling above a row of pearl lights.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 6000;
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

// Each accent has a five-step highlight with a staggered onset.
function att(offset: int): int {
  return 3 + (wave(offset) + 3) / 6;
}

export function paint() {
  if (W < 64 || H < 32) { return; }
  posts(0, 0, 2, H, glow(B, 5));
  rails(0, 0, W, 1, glow(A, 6));
  let n = min(18, W / 16);
  for (i in 0..18) {
    if (i >= n) { break; }
    let x = (W - n * 16) / 2 + i * 16;
    let d = 1 + wave(i * 8) / 8;
    let c = glow(A, att(i * 8));
    rails(x, 1, 16, d, glow(B, 4));
    rails(x, d, 2, 2, c);
    rails(x + 14, d, 2, 2, c);
    rails(x + 2, d + 2, 12, 2, c);
    rails(x + 5, d + 4, 6, 1, c);
    rails(x + 7, d + 6, 2, 2, #ffedd0);
  }
}
