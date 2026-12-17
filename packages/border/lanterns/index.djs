// border/lanterns 0.1.0: Suspended festival lanterns rocking above a braided tassel fringe.
// This is the bottom layer; put text above it. Designed for 64x32 and up.
import { glow } from "border/ring";

let W = 192;
let H = 64;
let A = 0;
let B = 7;
let primary: int[8] = [0, 2, 6, 5, 1, 4, 5, 2];
let accent: int[8] = [7, 0, 3, 6, 0, 3, 0, 6];
let cycle = 6100;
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
  posts(0, 0, 1, H, glow(B, 4));
  rails(1, 0, W - 2, 2, glow(B, 5));
  for (j in 0..2) {
    let r = j * 19;
    let x = 6 + j * 13;
    let s = wave(r) / 6 - 2;
    let y = 4 + j * 2;
    let b = x + s;
    posts(x + 3, 2, 2, y - 1, glow(B, 6));
    posts(b + 2, y, 5, 9, glow(B, 7));
    posts(b, y + 2, 9, 5, glow(A, att(r)));
    posts(b + 1, y + 1, 7, 7, glow(A, 6));
    posts(b + 3, y + 2, 2, 5, glow(B, att(r)));
    posts(b + 4 + s / 2, y + 9, 2, 2, glow(B, 6));
  }
  let m = W / 2;
  for (i in 0..7) {
    let h = 2 + wave(5 * i + 8) / 6;
    posts(m - 2 - 4 * i, H - h, 2, h, glow(A, 5));
  }
}
