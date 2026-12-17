// border/cassette 0.1.0: Twin cassette spools with turning spokes and a rocking tape meter.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 4500;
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
  rails(0, 1, W, 2, glow(B, 4));
  posts(1, 3, 2, H - 6, glow(A, 4));
  let mid = H / 2;
  posts(0, mid - 5, 14, 10, glow(B, 6));
  posts(2, mid - 7, 10, 14, glow(B, 6));
  posts(2, mid - 4, 10, 8, #000000);
  posts(3, mid - 5, 8, 10, #000000);
  posts(6, mid - 1, 2, 2, glow(A, 6));
  for (i in 0..3) {
    let a = fix((phase * 360 / 48 + i * 120) % 360);
    let x = 6 + int(cos(a) * 4);
    let y = mid - 1 + int(sin(a) * 4);
    posts(x, y, 2, 2, glow(A, 7));
  }
  let vu = 2 + wave(0) / 4;
  for (j in 0..8) {
    four(W / 2 - 3 - j * 4, 0, 3, 5, glow(A, j < vu ? 6 : 2));
  }
}
