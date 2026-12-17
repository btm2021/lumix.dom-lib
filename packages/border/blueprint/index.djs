// border/blueprint 0.1.0: Drafting grid corners with floating reference marks and sliding dimension lines.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 5400;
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
  rails(0, 2, W, 1, glow(A, 4));
  posts(2, 0, 1, H, glow(A, 4));
  for (j in 0..3) {
    let z = j * 5 + 4;
    four(z, 0, 1, 15, glow(B, 5));
    four(0, z, 15, 1, glow(B, 5));
  }
  let shift = wave(0) / 4;
  let d = W / 2 - 7 - shift;
  four(d - 3, 4, 7, 2, glow(A, 7));
  four(d, 1, 1, 8, glow(A, 7));
  let cy = H / 2;
  posts(0, cy - shift / 2 - 2, 7, 1, glow(A, 6));
  posts(0, cy + shift / 2 + 1, 7, 1, glow(A, 6));
  posts(4, cy - 4, 1, 8, glow(A, 6));
}
