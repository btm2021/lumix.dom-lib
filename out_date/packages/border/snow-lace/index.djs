// border/snow-lace 0.1.0: Six-point frost rosettes forming crystal tips above a lace hem.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 7200;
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

export function paint() {
  if (W < 64 || H < 32) { return; }
  rails(0, 1, W, 1, glow(B, 6));
  posts(0, 0, 2, H, glow(B, 5));
  let n = min(12, W / 24);
  for (i in 0..12) {
    if (i >= n) { break; }
    let x = (W - n * 24) / 2 + 11 + i * 24;
    let q = wave(i * 10);
    let k = 1 + q / 9;
    let c = glow(A, 4 + q / 8);
    rails(x, 0, 2, 9 + k, c);
    rails(x - 1, 4, 4, 4, glow(B, 7));
    for (j in 0..3) {
      let dx = 2 * j + 1;
      rails(x - dx, 4 - j, 2, 2, c);
      rails(x + dx, 4 - j, 2, 2, c);
      rails(x - dx, 6 + j, 2, 2, c);
      rails(x + dx, 6 + j, 2, 2, c);
    }
    rails(x - 5, 2, k, 1, c);
    rails(x + 7 - k, 2, k, 1, c);
    rails(x - 5, 9, k, 1, c);
    rails(x + 7 - k, 9, k, 1, c);
  }
}
