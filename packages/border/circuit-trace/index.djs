// border/circuit-trace 0.1.0: Right-angle circuit traces with alternating via lights and charging pads.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 4400;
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
  let mid = W / 2;
  for (i in 0..3) {
    let d = 1 + i * 3;
    let e = 9 + i * 5;
    let c = glow(A, 5 - i);
    four(e, d, mid - e - 7, 1, c);
    four(e, d, 1, 5, c);
    four(e - 1, d + 4, 3, 3, glow(B, att(i * 8)));
    four(d, d, 1, 10, c);
    four(d, d, 5, 1, c);
    four(d - 1, d + 9, 3, 3, glow(A, att(24 + i * 8)));
  }
  let k = 2 + wave(0) / 4;
  rails(mid - 4, 0, 8, 9, glow(A, 3));
  rails(mid - 3, 8 - k, 6, k, glow(B, 7));
  posts(1, H / 2 - 2, 6, 4, glow(A, att(24)));
}
