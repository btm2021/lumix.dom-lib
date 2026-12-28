// fx/embers 0.1.0: sparks rising from below the bottom edge with a small sideways wobble; the colour follows the height (4 steps,
// hot at the bottom, cool at the top) and each spark has a dimmer pixel under it. Cost on the card: ~40 steps per ember per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Ember colour. */
export enum Tint { fire, green, blue }

let W = 192;
let H = 64;
let n = 36;
let tint = 0;
let sp = 2;
let xs: int[40];
let ys: int[40];
let vs: int[40];
let ph: fix[40];
let ws: fix[40];
let sx: int[40];

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #0a2a10 : (l == 1 ? #186028 : (l == 2 ? #40c060 : #d0ffa0)); }
  if (t == 2) { return l == 0 ? #081838 : (l == 1 ? #103c80 : (l == 2 ? #3090e0 : #b0f0ff)); }
  return l == 0 ? #2a0804 : (l == 1 ? #701808 : (l == 2 ? #e05010 : #ffd070));
}

function ember(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (H + rand(8)) << 8;
  vs[i] = (6 + rand(6)) * sp;
  ph[i] = fix(rand(360));
  ws[i] = fix(100 + rand(150)) / 1000;
  sx[i] = xs[i] >> 8;
}

/** w, h: canvas size (cv.w, cv.h). count: embers 1..40 (default 36). tintv: Tint. speedv: 1..10 rising speed (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 40);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { ember(i, true); i++; }
}

/** Raises and wobbles every ember by dt (ms, clamped to 100); one past the top starts again below the bottom. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] -= vs[i] * d;
    ph[i] += ws[i] * d;
    if (ph[i] >= 360.0) { ph[i] -= 360.0; }
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * 2);
    if (ys[i] < -256) { ember(i, false); }
    i++;
  }
}

/** Draws every ember in the colour of its height, with a dimmer pixel below. */
export function paint() {
  let i = 0;
  while (i < n) {
    let y = ys[i] >> 8;
    let l = y < 0 ? 0 : (y * 4 / H > 3 ? 3 : y * 4 / H);
    pixel(sx[i], y, col(tint, l));
    if (l > 0) { pixel(sx[i], y + 1, col(tint, l - 1)); }
    i++;
  }
}
