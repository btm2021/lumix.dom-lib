// fx/snow 0.1.0: snowflakes drifting down with a gentle sine sway, three depth layers (near flakes are 3x3 crosses, faster, brighter),
// optional sideways wind. Cost on the card: ~60 steps per flake per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Flake colour family. */
export enum Tint { white, ice, warm }

let W = 192;
let H = 64;
let n = 36;
let tint = 0;
let wind = 0;            // 1/256 px per ms, sideways
let sp = 2;
let lim = 0;             // (H + 2) in 1/256 px
let xs: int[48];         // 1/256 px, x without sway
let ys: int[48];
let vs: int[48];
let zs: byte[48];        // depth 0 (far) .. 2 (near)
let ph: fix[48];         // sway phase, degrees
let ws: fix[48];         // sway speed, degrees per ms
let sx: int[48];         // x to draw (computed in step)

function col(t: int, z: int): color {
  if (t == 1) { return z == 0 ? #203038 : (z == 1 ? #5890a8 : #b8e8ff); }
  if (t == 2) { return z == 0 ? #302418 : (z == 1 ? #907048 : #ffe0a0); }
  return z == 0 ? #303030 : (z == 1 ? #909090 : #ffffff);
}

function flake(i: int, anywhere: bool) {
  let z = rand(3);
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 2 - rand(6)) << 8;
  vs[i] = (1 + z + rand(2)) * sp;
  zs[i] = z;
  ph[i] = fix(rand(360));
  ws[i] = fix(60 + rand(80)) / 1000;
  sx[i] = xs[i] >> 8;
}

/**
 * w, h: canvas size (cv.w, cv.h). count: flakes 1..48 (default 36). tintv: Tint (0 white, 1 ice, 2 warm).
 * windv: -10..10 sideways drift (0 none, > 0 to the right). speedv: 1..10 fall speed (default 2).
 */
export function setup(w: int, h: int, count: int, tintv: int, windv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 48);
  tint = clamp(tintv, 0, 2);
  wind = clamp(windv, -10, 10) * 2;
  sp = clamp(speedv, 1, 10);
  lim = (H + 2) << 8;
  let i = 0;
  while (i < n) { flake(i, true); i++; }
}

/** Moves and sways every flake by dt (ms, clamped to 100); a flake leaving the bottom starts again at the top. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let wm = W << 8;
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    xs[i] += wind * d;
    if (xs[i] < 0) { xs[i] += wm; } else if (xs[i] >= wm) { xs[i] -= wm; }
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * (1 + zs[i]));
    if (ys[i] > lim) { flake(i, false); }
    i++;
  }
}

/** Draws every flake: a dot far, 2x2 middle, a 3x3 cross near. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = sx[i];
    let y = ys[i] >> 8;
    if (zs[i] == 2) {
      fill(x + 1, y, 1, 3, col(tint, 2));
      fill(x, y + 1, 3, 1, col(tint, 2));
    } else if (zs[i] == 1) { fill(x, y, 2, 2, col(tint, 1)); } else { pixel(x, y, col(tint, 0)); }
    i++;
  }
}
