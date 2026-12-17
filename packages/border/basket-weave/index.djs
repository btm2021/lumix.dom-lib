// border/basket-weave 0.1.0: Overlapping strips that alternate between over and under in a woven frame.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 4900;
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
  rails(0, 0, W, 6, glow(B, 2));
  posts(0, 6, 4, H - 12, glow(A, 4));
  let n = min(28, (W - 4) / 10);
  for (j in 0..28) {
    if (j >= n) { break; }
    let x = (W - n * 10) / 2 + j * 10;
    let lev = att(j % 2 * 24);
    rails(x, 1, 9, 4, glow(A, lev));
    rails(x, 1, 9, 1, glow(A, min(7, lev + 1)));
    rails(x + 3, 0, 4, 6, glow(B, 10 - lev));
    rails(x + 3, 0, 1, 6, glow(B, 6));
  }
  let y = 7;
  let gap = max(8, H / 22);
  while (y + 4 <= H - 7) {
    posts(0, y, 5, 3, glow(B, att(10)));
    y += gap;
  }
}
