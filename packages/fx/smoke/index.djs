// fx/smoke 0.1.0: puffs of smoke rising from one spot at the bottom: 2x2 bright, then 3x3, then 4x4 dim as each ages, drifting
// with the wind. Cost on the card: ~35 steps per puff per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Smoke colour. */
export enum Tint { grey, warm, blue }

let W = 192;
let H = 64;
let n = 14;
let tint = 0;
let sp = 2;
let sxp = 96;            // source x, px
let wind = 4;            // 1/256 px per ms
let xs: int[24];         // 1/256 px
let ys: int[24];
let vs: int[24];
let dr: int[24];         // own sideways drift, 1/256 px per ms
let ag: int[24];         // age, ms
let lf: int[24];         // life, ms

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #281a0a : (l == 1 ? #50381a : #906830); }
  if (t == 2) { return l == 0 ? #141e34 : (l == 1 ? #2c3c5c : #50709c); }
  return l == 0 ? #202020 : (l == 1 ? #404040 : #747474);
}

function puff(i: int, anywhere: bool) {
  lf[i] = 3000 + rand(2000);
  vs[i] = (3 + rand(3)) * sp;
  dr[i] = rand(5) - 2;
  ag[i] = anywhere ? rand(lf[i]) : 0;
  xs[i] = (sxp + rand(9) - 4) << 8;
  ys[i] = (H << 8) - vs[i] * ag[i];
  xs[i] += (wind + dr[i]) * ag[i];
}

/** w, h: canvas size (cv.w, cv.h). count: puffs 1..24 (default 14). tintv: Tint. src: source x, 0..100 % of the width (default 50). windv: -10..10 (default 2, > 0 to the right). speedv: 1..10 (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, src: int, windv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, 24);
  tint = clamp(tintv, 0, 2);
  sxp = W * clamp(src, 0, 100) / 100;
  wind = clamp(windv, -10, 10);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { puff(i, true); i++; }
}

/** Raises and drifts every puff by dt (ms, clamped to 100); a puff that is too old starts again at the source. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ag[i] += d;
    ys[i] -= vs[i] * d;
    xs[i] += (wind + dr[i]) * d;
    if (ag[i] >= lf[i]) { puff(i, false); }
    i++;
  }
}

/** Draws every puff: 2x2 young, 3x3 middle-aged, 4x4 old and dim. */
export function paint() {
  let i = 0;
  while (i < n) {
    let f = ag[i] * 3 / lf[i];
    let x = xs[i] >> 8;
    let y = ys[i] >> 8;
    if (f == 0) { fill(x, y, 2, 2, col(tint, 2)); } else if (f == 1) { fill(x - 1, y - 1, 3, 3, col(tint, 1)); } else { fill(x - 1, y - 1, 4, 4, col(tint, 0)); }
    i++;
  }
}
