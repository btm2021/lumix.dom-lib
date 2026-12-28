// border/cloud-scroll 0.1.0: Layered cloud curls lifting gently around a moonlit rim.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 7800;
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
  rails(0, 0, W, 1, glow(B, 5));
  posts(0, 1, 1, H - 2, glow(B, 5));
  for (i in 0..2) {
    let x = 2 + 13 * i;
    let k = wave(24 * i);
    let y = 1 + i * 3 + k / 10;
    let c = glow(A, 4 + k / 8);
    four(x, y + 3, 14, 2, c);
    four(x + 2, y + 1, 8, 2, c);
    four(x + 4, y, 4, 1, c);
    four(x + 10, y + 2, 2, 2, c);
    four(x + 6, y + 2, 3, 2, glow(B, 4));
  }
  let m = W / 2;
  rails(m - 4, 1, 8, 5, glow(A, att(18)));
  rails(m - 2, 0, 4, 7, glow(A, att(18)));
  rails(m - 1, 1, 5, 4, #000000);
}
