// border/filmstrip 0.1.0: Cinema sprocket strips with opening side shutters and a three-beat cue.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 4700;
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
  rails(0, 0, W, 6, glow(A, 5));
  let n = min(36, (W - 4) / 8);
  for (i in 0..36) {
    if (i >= n) { break; }
    let x = (W - 8 * n) / 2 + i * 8;
    rails(x + 2, 1, 4, 3, #000000);
  }
  let u = 2 + wave(0) / 3;
  posts(0, 6, u, H - 12, glow(B, 3));
  posts(u - 2, 6, 2, H - 12, glow(B, 6));
  let m = W / 2;
  rails(m - 13, 0, 26, 6, #000000);
  for (j in 0..3) {
    rails(m - 10 + 8 * j, 1, 4, 4, glow(B, att(16 * j)));
  }
}
