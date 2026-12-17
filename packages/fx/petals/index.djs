// fx/petals 0.1.0: small petals drifting diagonally with a soft flutter (3x2 or 2x3, a brighter 1 px on the edge). Cost on the card:
// ~45 steps per petal per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Petal colours. */
export enum Tint { pink, white, peach }

let W = 192;
let H = 64;
let n = 24;
let tint = 0;
let wind = 6;            // 1/256 px per ms
let sp = 2;
let lim = 0;
let xs: int[32];
let ys: int[32];
let vs: int[32];
let ph: fix[32];
let ws: fix[32];
let sx: int[32];

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #a0a0a8 : (k == 1 ? #e0e0e8 : #ffffff); }
  if (t == 2) { return k == 0 ? #e07860 : (k == 1 ? #e8a070 : #ffc890); }
  return k == 0 ? #c86888 : (k == 1 ? #e890b0 : #f8c0d0);
}

function petal(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 2 - rand(8)) << 8;
  vs[i] = (1 + rand(3)) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(120 + rand(120)) / 1000;
  sx[i] = xs[i] >> 8;
}

/** w, h: canvas size (cv.w, cv.h). count: petals 1..32 (default 24). tintv: Tint. windv: -10..10 (default 3, > 0 to the right). speedv: 1..10 (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, windv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 32);
  tint = clamp(tintv, 0, 2);
  wind = clamp(windv, -10, 10) * 2;
  sp = clamp(speedv, 1, 10);
  lim = (H + 2) << 8;
  let i = 0;
  while (i < n) { petal(i, true); i++; }
}

/** Moves and flutters every petal by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let wm = W << 8;
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    xs[i] += (wind + vs[i]) * d;
    if (xs[i] < 0) { xs[i] += wm; } else if (xs[i] >= wm) { xs[i] -= wm; }
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 2);
    if (ys[i] > lim) { petal(i, false); }
    i++;
  }
}

/** Draws every petal: wide (3x2) in the first half of the flutter, tall (2x3) in the second, plus a bright edge pixel. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = sx[i];
    let y = ys[i] >> 8;
    if (ph[i] < 180.0) {
      fill(x, y, 3, 2, col(tint, 1));
      pixel(x + 2, y, col(tint, 2));
    } else {
      fill(x, y, 2, 3, col(tint, 0));
      pixel(x, y, col(tint, 2));
    }
    i++;
  }
}
