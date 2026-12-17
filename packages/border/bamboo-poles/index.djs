// border/bamboo-poles 0.1.0: Jointed bamboo poles with pairs of leaves lifting in a breeze.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 6900;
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
  posts(1, 0, 4, H, glow(A, 3));
  posts(2, 0, 2, H, glow(A, 6));
  rails(5, 1, W - 10, 1, glow(B, 4));
  let n = min(7, max(2, H / 18));
  for (i in 0..7) {
    if (i >= n) { break; }
    let y = muldiv(2 * i + 1, H, 2 * n);
    let s = wave(8 * i) / 8;
    posts(0, y - 1, 6, 2, glow(B, att(8 * i + 20)));
    posts(5, y - 1, 3, 2, glow(A, 4));
    posts(7, y - 2 - s / 2, 4, 2, glow(A, 6));
    posts(10, y - 3 - s, 4, 2, glow(A, 5));
    posts(6, y + 1, 3, 2, glow(A, 5));
    posts(8, y + 2 + s / 2, 4, 2, glow(A, 4));
  }
  four(0, 0, 6, 3, glow(B, 6));
}
