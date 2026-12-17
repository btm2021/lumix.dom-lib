// border/stadium 0.1.0: Corner floodlight banks with paired score rails and a soft crowd swell.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 5800;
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
  posts(0, 0, 2, H, glow(B, 4));
  rails(0, 0, W, 1, glow(A, 4));
  four(1, 0, 17, 10, glow(B, 2));
  for (r in 0..3) {
    for (j in 0..5) {
      let c = glow(r == 0 ? A : B, att(10 * r + j * 2));
      four(2 + 3 * j, 1 + 3 * r, 2, 2, c);
    }
  }
  let span = W / 2 - 21;
  let k = 1 + muldiv(span - 1, wave(0), 24);
  four(W / 2 - k - 1, 2, k, 2, glow(A, 6));
  four(W / 2 - k - 1, 4, k, 1, glow(A, 3));
  rails(W / 2 - 1, 0, 2, 6, #fcffe8);
  posts(0, H / 2 - 4, 5, 8, glow(A, att(24)));
}
