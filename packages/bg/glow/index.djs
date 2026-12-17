// bg/glow 0.1.0: a soft glow in the middle of the canvas: four nested rounded rectangles, dimmest outside, that breathe
// between 55% and 100% of their size. Black elsewhere, so text over it stays readable. The phase is quantised, so
// draw() runs at most 64 times a period. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour family. */
export enum Tone { warm, pink, blue }

let W = 192;
let H = 64;
let tone = 0;
let per = 5000;
let big = 60;
let tm = 0;
let m = 255;             // breath scale 140..255

function gl_col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #14041c : (l == 1 ? #380a48 : (l == 2 ? #801c88 : #d044b8)); }
  if (t == 2) { return l == 0 ? #04101c : (l == 1 ? #0a2848 : (l == 2 ? #1860a0 : #50b4f0)); }
  return l == 0 ? #1c0c04 : (l == 1 ? #482410 : (l == 2 ? #944c1c : #e09440));
}

function rr(x: int, y: int, w: int, h: int, c: color) {
  fill(x + 3, y, w - 6, h, c);
  fill(x, y + 3, w, h - 6, c);
  fill(x + 1, y + 1, w - 2, h - 2, c);
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 warm, 1 pink, 2 blue; default 0). period: ms per breath 2000..12000
 * (default 5000). size: share of the canvas the outer rectangle fills at its biggest, % 30..100 (default 60).
 */
export function setup(w: int, h: int, tonev: int, period: int, size: int) {
  W = max(16, w);
  H = max(16, h);
  tone = clamp(tonev, 0, 2);
  per = clamp(period, 2000, 12000);
  big = clamp(size, 30, 100);
}

/** Advances the breath by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  let p = tm * 512 / per;
  p = p < 256 ? p : 511 - p;
  p = p - p % 8;
  m = 140 + p * 115 / 255;
}

/** Draws the four rectangles, outer first. */
export function paint() {
  for (k in 0..4) {
    let hx = W * (4 - k) * m * big / (8 * 255 * 100);
    let hy = H * (4 - k) * m * big / (8 * 255 * 100);
    rr(W / 2 - hx, H / 2 - hy, hx * 2, hy * 2, gl_col(tone, k));
  }
}
