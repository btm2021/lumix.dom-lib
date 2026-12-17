// fx/rain 0.1.0: slanted rain: each drop is a bright head with a dim tail of 2..6 px (near drops are longer, faster, brighter).
// Cost on the card: ~25 steps per drop per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Rain colour family. */
export enum Tint { blue, white, teal }

let W = 192;
let H = 64;
let n = 40;
let tint = 0;
let sl = 1;              // px sideways per 4 px down
let sp = 2;
let lim = 0;
let xs: int[48];         // 1/256 px
let ys: int[48];
let vs: int[48];         // 1/256 px per ms, down
let zs: byte[48];

function col(t: int, z: int): color {
  if (t == 1) { return z == 0 ? #404050 : (z == 1 ? #9090a8 : #f0f0ff); }
  if (t == 2) { return z == 0 ? #104048 : (z == 1 ? #30a0b0 : #90f0f0); }
  return z == 0 ? #203070 : (z == 1 ? #5078d0 : #a8d0ff);
}

function drop(i: int, anywhere: bool) {
  let z = rand(3);
  xs[i] = rand(W + 16) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 4 - rand(16)) << 8;
  vs[i] = (14 + z * 6 + rand(4)) * sp;
  zs[i] = z;
}

/**
 * w, h: canvas size (cv.w, cv.h). count: drops 1..48 (default 40). tintv: Tint (0 blue, 1 white, 2 teal).
 * slant: -4..4 px sideways per 4 px down (default 1; > 0 leans right). speedv: 1..10 (default 2).
 */
export function setup(w: int, h: int, count: int, tintv: int, slant: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 48);
  tint = clamp(tintv, 0, 2);
  sl = clamp(slant, -4, 4);
  sp = clamp(speedv, 1, 10);
  lim = (H + 2) << 8;
  let i = 0;
  while (i < n) { drop(i, true); i++; }
}

/** Moves every drop by dt (ms, clamped to 100); a drop past the bottom starts again above the top. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    xs[i] += vs[i] * sl * d / 4;
    if (ys[i] > lim) { drop(i, false); }
    i++;
  }
}

/** Draws every drop: head in the layer colour, tail in the dim colour. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = (xs[i] >> 8) - 8;
    let y = ys[i] >> 8;
    pixel(x, y, col(tint, zs[i]));
    let k = 1;
    while (k <= 2 + zs[i] * 2) { pixel(x - k * sl / 4, y - k, col(tint, 0)); k++; }
    i++;
  }
}
