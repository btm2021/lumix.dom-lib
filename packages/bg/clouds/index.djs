// bg/clouds 0.1.0: clouds drifting sideways over a three-band sky. Two layers: the far clouds are dimmer, smaller and slow,
// the near ones brighter, bigger and twice as fast. A cloud is three stacked bars (a small bump, a body, a flat base).
// State moves in 40 ms ticks (draw() at most 25 times a second). Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 8;

/** Sky and cloud colours. */
export enum Tone { dusk, dawn, storm }

let W = 192;
let H = 64;
let n = 5;
let tone = 0;
let sp = 2;
let acc = 0;
let xs: int[8];          // 1/256 px
let ys: int[8];
let cw: int[8];          // width px
let lay: byte[8];        // 1: near layer

function sk_col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #1c1034 : (k == 1 ? #3a1848 : #68285a); }
  if (t == 2) { return k == 0 ? #0c1014 : (k == 1 ? #141a20 : #1c242c); }
  return k == 0 ? #060c24 : (k == 1 ? #0c1634 : #142446);
}
function cl_col(t: int, nr: bool): color {
  if (t == 1) { return nr ? #b0607c : #70386a; }
  if (t == 2) { return nr ? #3c4850 : #242c34; }
  return nr ? #34507c : #1e3050;
}

function cloud(x: int, y: int, w: int, c: color) {
  fill(x + w / 3, y, w / 3, 2, c);
  fill(x + w / 6, y + 2, w * 2 / 3, 2, c);
  fill(x, y + 4, w, 3, c);
}

/**
 * w, h: canvas size (cv.w, cv.h). count: clouds 2..8 (default 5; every other one is a near cloud). tonev: Tone (0 dusk,
 * 1 dawn, 2 storm; default 0). speed: 1..6 (default 2, near clouds twice as fast).
 */
export function setup(w: int, h: int, count: int, tonev: int, speed: int) {
  W = max(32, w);
  H = max(16, h);
  n = clamp(count, 2, MAXN);
  tone = clamp(tonev, 0, 2);
  sp = clamp(speed, 1, 6);
  let i = 0;
  while (i < n) {
    lay[i] = i % 2;
    cw[i] = lay[i] == 1 ? 36 + rand(20) : 22 + rand(14);
    xs[i] = (i * W / n + rand(W / n)) << 8;
    ys[i] = lay[i] == 1 ? H / 3 + rand(H / 2 - 7) : rand(H / 2 - 7);
    i++;
  }
}

/** Drifts every cloud to the right by the 40 ms ticks in dt; a cloud that left starts again at the left edge. */
export function step(dt: time) {
  acc += clamp(int(dt), 0, 100);
  if (acc < 40) { return; }
  let k = acc / 40;
  acc -= k * 40;
  let i = 0;
  while (i < n) {
    xs[i] += (lay[i] == 1 ? sp * 8 : sp * 4) * k;
    if ((xs[i] >> 8) > W) { xs[i] = (0 - cw[i]) << 8; }
    i++;
  }
}

/** Paints the sky, the far clouds, then the near ones. */
export function paint() {
  fill(0, 0, W, H / 3, sk_col(tone, 0));
  fill(0, H / 3, W, H / 3, sk_col(tone, 1));
  fill(0, H * 2 / 3, W, H - H * 2 / 3, sk_col(tone, 2));
  let i = 0;
  while (i < n) { if (lay[i] == 0) { cloud(xs[i] >> 8, ys[i], cw[i], cl_col(tone, false)); } i++; }
  i = 0;
  while (i < n) { if (lay[i] == 1) { cloud(xs[i] >> 8, ys[i], cw[i], cl_col(tone, true)); } i++; }
}
