// fx/bubbles 0.1.0: bubbles rising and wobbling sideways: a 3x3 diamond, a 4x4 ring or a 5x5 ring, the rings with a bright
// highlight. Cost on the card: ~50 steps per bubble per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Bubble colours. */
export enum Tint { cyan, pink, white }

let W = 192;
let H = 64;
let n = 14;
let tint = 0;
let sp = 2;
let xs: int[24];         // 1/256 px
let ys: int[24];
let vs: int[24];         // 1/256 px per ms, up
let zs: byte[24];        // size 0..2
let ph: fix[24];
let ws: fix[24];
let sx: int[24];

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #703058 : (k == 1 ? #d070b0 : #ffd0f0); }
  if (t == 2) { return k == 0 ? #404048 : (k == 1 ? #9898b0 : #f0f0ff); }
  return k == 0 ? #1a5870 : (k == 1 ? #40b0d8 : #c0f0ff);
}

function bubble(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (H + 1 + rand(10)) << 8;
  zs[i] = rand(3);
  vs[i] = (3 + rand(3) - zs[i]) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(80 + rand(80)) / 1000;
  sx[i] = xs[i] >> 8;
}

/** w, h: canvas size (cv.w, cv.h). count: bubbles 1..24 (default 14). tintv: Tint. speedv: 1..10 rising speed (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 24);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { bubble(i, true); i++; }
}

/** Raises and wobbles every bubble by dt (ms, clamped to 100); one past the top starts again at the bottom. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] -= vs[i] * d;
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 3);
    if (ys[i] < -1536) { bubble(i, false); }
    i++;
  }
}

/** Draws every bubble. */
export function paint() {
  let i = 0;
  while (i < n) {
    let x = sx[i];
    let y = ys[i] >> 8;
    if (zs[i] == 0) {
      pixel(x + 1, y, col(tint, 0));
      pixel(x, y + 1, col(tint, 0));
      pixel(x + 2, y + 1, col(tint, 0));
      pixel(x + 1, y + 2, col(tint, 0));
    } else if (zs[i] == 1) {
      fill(x + 1, y, 2, 1, col(tint, 1));
      fill(x, y + 1, 1, 2, col(tint, 1));
      fill(x + 3, y + 1, 1, 2, col(tint, 1));
      fill(x + 1, y + 3, 2, 1, col(tint, 1));
      pixel(x + 1, y + 1, col(tint, 2));
    } else {
      fill(x + 1, y, 3, 1, col(tint, 1));
      fill(x, y + 1, 1, 3, col(tint, 1));
      fill(x + 4, y + 1, 1, 3, col(tint, 1));
      fill(x + 1, y + 4, 3, 1, col(tint, 1));
      fill(x + 1, y + 1, 2, 1, col(tint, 2));
      pixel(x + 1, y + 2, col(tint, 2));
    }
    i++;
  }
}
