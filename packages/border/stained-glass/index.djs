// border/stained-glass 0.1.0: Lead-lined mosaic panes with uneven facets catching alternating light.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 8100;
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
  let n = min(12, W / 24);
  for (i in 0..12) {
    if (i >= n) { break; }
    let x = (W - 24 * n) / 2 + i * 24;
    let sep = 10 + i % 3 * 2;
    let q = wave(9 * i);
    let c = glow(A, 3 + q / 6);
    let g = glow(B, 7 - q / 6);
    for (j in 0..4) {
      let d = sep + j * 2 - 3;
      rails(x + 1, 2 * j, d - 1, 2, c);
      rails(x + d + 1, 2 * j, 23 - d, 2, g);
    }
    rails(x + 2, 1, 3, 2, glow(A, 7));
  }
  let y = 9;
  let gap = max(8, H / 22);
  while (y + 6 <= H - 8) {
    posts(0, y, 5, 6, glow(A, att(y % 48)));
    posts(1, y + 1, 2, 2, glow(B, 7));
    y += gap;
  }
}
