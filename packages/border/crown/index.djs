// border/crown 0.1.0: A gold coronet rising at the top with faceted pendant gems below.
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
  let m = W / 2;
  posts(1, 2, 2, H - 4, glow(A, 5));
  rails(1, 1, W - 2, 1, glow(A, 4));
  four(0, 0, 5, 5, glow(B, 6));
  let u = wave(0) / 8;
  fill(m - 13, 8, 26, 3, glow(A, 6));
  fill(m - 11, 11, 22, 1, glow(B, 5));
  for (i in 0..3) {
    let x = m - 9 + i * 9;
    let y = i == 1 ? 3 - u : 2 + u / 2;
    fill(x - 1, y, 3, 8 - y, glow(A, 7));
    fill(x - 3, y + 2, 7, 7 - y, glow(A, 5));
    fill(x - 1, y, 3, 2, glow(B, att(i * 8)));
  }
  for (j in 0..4) {
    fill(m - 7 + j * 2, H - 3 - j, 14 - j * 4, 2, glow(A, att(18 + j * 3)));
  }
  four(m - 24, 0, 4, 4, glow(A, att(24)));
  four(m - 30, 0, 3, 3, glow(B, att(4)));
}
