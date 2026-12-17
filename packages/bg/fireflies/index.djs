// bg/fireflies 0.1.0: fireflies on black. Each one drifts on a slow random walk (wrapping at the edges) and blinks: a
// 1.4 second pulse in a 4.8 second cycle, with its own phase; a lit one is a bright 2x2 dot in a dim 4x4 square.
// State moves in 40 ms ticks (draw() at most 25 times a second). Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 16;

/** Colour family. */
export enum Tone { lime, amber, cyan }

let W = 192;
let H = 64;
let n = 12;
let tone = 0;
let acc = 0;
let tk = 0;              // ticks, wrapped at 120
let xs: int[16];         // 1/256 px
let ys: int[16];
let vx: int[16];         // 1/256 px per tick
let vy: int[16];
let ph: int[16];         // blink phase 0..119

// colour of level l (0..3): constants only (card canvas)
function ff_col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #281400 : (l == 1 ? #683800 : (l == 2 ? #c07410 : #ffc850)); }
  if (t == 2) { return l == 0 ? #042028 : (l == 1 ? #0c5868 : (l == 2 ? #20a8c0 : #90f0ff)); }
  return l == 0 ? #1c2800 : (l == 1 ? #4c6808 : (l == 2 ? #98b820 : #e0ff60));
}

/** w, h: canvas size (cv.w, cv.h). count: fireflies 3..16 (default 12). tonev: Tone (0 lime, 1 amber, 2 cyan; default 0). */
export function setup(w: int, h: int, count: int, tonev: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 3, MAXN);
  tone = clamp(tonev, 0, 2);
  let i = 0;
  while (i < n) {
    xs[i] = rand(W) << 8;
    ys[i] = rand(H) << 8;
    vx[i] = rand(31) - 15;
    vy[i] = rand(31) - 15;
    ph[i] = rand(120);
    i++;
  }
}

/** Moves every firefly by the 40 ms ticks in dt. */
export function step(dt: time) {
  acc += clamp(int(dt), 0, 100);
  if (acc < 40) { return; }
  let k = acc / 40;
  acc -= k * 40;
  tk = (tk + k) % 120;
  let wm = W << 8;
  let hm = H << 8;
  let i = 0;
  while (i < n) {
    vx[i] = clamp(vx[i] + rand(5) - 2, 0 - 24, 24);
    vy[i] = clamp(vy[i] + rand(5) - 2, 0 - 24, 24);
    xs[i] = (xs[i] + vx[i] * k + wm) % wm;
    ys[i] = (ys[i] + vy[i] * k + hm) % hm;
    i++;
  }
}

/** Draws every lit firefly: a dim square, then the bright centre. */
export function paint() {
  let i = 0;
  while (i < n) {
    let q = (tk + ph[i]) % 120;
    if (q < 36) {
      let l = (q < 18 ? q : 35 - q) / 5;
      if (l > 0) {
        let x = xs[i] >> 8;
        let y = ys[i] >> 8;
        fill(x - 1, y - 1, 4, 4, ff_col(tone, l - 1));
        fill(x, y, 2, 2, ff_col(tone, l));
      }
    }
    i++;
  }
}
