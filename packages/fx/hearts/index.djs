// fx/hearts 0.1.0: pixel hearts floating up with a soft sway: small 3x3 (dim) and big 5x4 (bright, with a highlight).
// Cost on the card: ~45 steps per heart per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Heart colours. */
export enum Tint { pink, red, violet }

let W = 192;
let H = 64;
let n = 12;
let tint = 0;
let sp = 2;
let xs: int[24];
let ys: int[24];
let vs: int[24];
let zs: byte[24];        // 0 small, 1 big
let ph: fix[24];
let ws: fix[24];
let sx: int[24];

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #801818 : (k == 1 ? #e02828 : #ff9090); }
  if (t == 2) { return k == 0 ? #6030a0 : (k == 1 ? #a060e0 : #e0b0ff); }
  return k == 0 ? #a02050 : (k == 1 ? #e04080 : #ffa0c8);
}

function heart(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (H + 1 + rand(12)) << 8;
  zs[i] = rand(2);
  vs[i] = (3 + zs[i] * 2 + rand(2)) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(60 + rand(60)) / 1000;
  sx[i] = xs[i] >> 8;
}

/** w, h: canvas size (cv.w, cv.h). count: hearts 1..24 (default 12). tintv: Tint. speedv: 1..10 rising speed (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 24);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { heart(i, true); i++; }
}

/** Raises and sways every heart by dt (ms, clamped to 100); one past the top starts again at the bottom. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] -= vs[i] * d;
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 4);
    if (ys[i] < -1536) { heart(i, false); }
    i++;
  }
}

/** Draws every heart. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = sx[i];
    let y = ys[i] >> 8;
    if (zs[i] == 0) {
      pixel(x, y, col(tint, 0));
      pixel(x + 2, y, col(tint, 0));
      fill(x, y + 1, 3, 1, col(tint, 0));
      pixel(x + 1, y + 2, col(tint, 0));
    } else {
      fill(x, y, 2, 1, col(tint, 1));
      fill(x + 3, y, 2, 1, col(tint, 1));
      fill(x, y + 1, 5, 1, col(tint, 1));
      fill(x + 1, y + 2, 3, 1, col(tint, 1));
      pixel(x + 2, y + 3, col(tint, 1));
      pixel(x + 1, y, col(tint, 2));
    }
    i++;
  }
}
