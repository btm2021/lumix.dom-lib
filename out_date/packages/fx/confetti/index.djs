// fx/confetti 0.1.0: paper pieces falling with a quick sway, spinning between 3x2 and 2x3; six colours per set. Cost on the card:
// ~45 steps per piece per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour set. */
export enum Tint { party, gold, pastel }

let W = 192;
let H = 64;
let n = 32;
let tint = 0;
let sp = 2;
let lim = 0;
let xs: int[40];
let ys: int[40];
let vs: int[40];
let ph: fix[40];
let ws: fix[40];
let sx: int[40];

function col(t: int, k: int): color {
  if (t == 1) {
    if (k == 0) { return #f0c030; }
    if (k == 1) { return #c89820; }
    if (k == 2) { return #ffe070; }
    if (k == 3) { return #c0c0c8; }
    return k == 4 ? #e0e0e8 : #a08020;
  }
  if (t == 2) {
    if (k == 0) { return #f090a0; }
    if (k == 1) { return #f0d080; }
    if (k == 2) { return #90e0a0; }
    if (k == 3) { return #90b0f0; }
    return k == 4 ? #d0a0f0 : #90e0e0;
  }
  if (k == 0) { return #e03040; }
  if (k == 1) { return #f0c020; }
  if (k == 2) { return #30c050; }
  if (k == 3) { return #3070f0; }
  return k == 4 ? #d040c0 : #30d0e0;
}

function piece(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 2 - rand(12)) << 8;
  vs[i] = (5 + rand(5)) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(200 + rand(200)) / 1000;
  sx[i] = xs[i] >> 8;
}

/** w, h: canvas size (cv.w, cv.h). count: pieces 1..40 (default 32). tintv: Tint. speedv: 1..10 fall speed (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 40);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  lim = (H + 2) << 8;
  let i = 0;
  while (i < n) { piece(i, true); i++; }
}

/** Moves and spins every piece by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 2);
    if (ys[i] > lim) { piece(i, false); }
    i++;
  }
}

/** Draws every piece, colour i % 6 of the set. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (ph[i] < 180.0) { fill(sx[i], ys[i] >> 8, 3, 2, col(tint, i % 6)); } else { fill(sx[i], ys[i] >> 8, 2, 3, col(tint, i % 6)); }
    i++;
  }
}
