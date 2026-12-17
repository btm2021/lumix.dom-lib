// fx/leaves 0.1.0: leaves tumbling down slowly, swaying wide and flipping between 4x3 and 3x4 as they turn. Cost on the card:
// ~55 steps per leaf per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Leaf colours. */
export enum Tint { autumn, green, mixed }

let W = 192;
let H = 64;
let n = 14;
let tint = 0;
let sp = 2;
let lim = 0;
let xs: int[24];         // 1/256 px, x without sway
let ys: int[24];
let vs: int[24];
let ph: fix[24];         // sway phase, degrees
let ws: fix[24];
let sx: int[24];
let fl: byte[24];        // 1: flat (3x2), 0: upright (2x3)

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #308828 : (k == 1 ? #68b838 : #a8c838); }
  if (t == 2) { return k == 0 ? #c04810 : (k == 1 ? #e0a020 : #68b838); }
  return k == 0 ? #c04810 : (k == 1 ? #e0a020 : #a02818);
}

function leaf(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 3 - rand(10)) << 8;
  vs[i] = (2 + rand(3)) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(40 + rand(60)) / 1000;
  sx[i] = xs[i] >> 8;
  fl[i] = 1;
}

/** w, h: canvas size (cv.w, cv.h). count: leaves 1..24 (default 14). tintv: Tint. speedv: 1..10 fall speed (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 24);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  lim = (H + 3) << 8;
  let i = 0;
  while (i < n) { leaf(i, true); i++; }
}

/** Moves, sways and turns every leaf by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 6);
    fl[i] = ph[i] < 180.0 ? 1 : 0;
    if (ys[i] > lim) { leaf(i, false); }
    i++;
  }
}

/** Draws every leaf, one of three colours each. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = sx[i];
    let y = ys[i] >> 8;
    if (fl[i] == 1) { fill(x, y, 4, 3, col(tint, i % 3)); } else { fill(x, y, 3, 4, col(tint, i % 3)); }
    i++;
  }
}
