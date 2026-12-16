// fx/rain 1.0.0: falling rain streaks on a canvas. Technique: particles with three depth layers (far drops are
// slower, shorter and dimmer), positions in 1/256 px integers, one fill() per drop.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// paint() never clears: it is an overlay. Draw a background (a bg/* package or clear()) before it.
// State is module-level and private to this module; nothing is allocated.

const MAXN = 64;

let W = 192;
let H = 64;
let n = 40;
let col: color = #66aaff;
let base = 16;           // speed unit, 1/256 px per ms (a drop falls at base * (layer + 2) .. + base)
let lim = 0;             // (H + 4) in 1/256 px: a drop below this starts again at the top
let xs: int[64];
let ys: int[64];         // 1/256 px
let vs: int[64];         // 1/256 px per ms
let ls: int[64];         // streak length, px
let cs: color[64];

// (re)spawns drop i: anywhere on the canvas at setup, just above the top afterwards
function drop(i: int, anywhere: bool) {
  let z = rand(3);                      // depth layer 0 far .. 2 near
  xs[i] = rand(W);
  ys[i] = anywhere ? rand(H) << 8 : (0 - rand(12)) << 8;
  vs[i] = base * (z + 2) + rand(base);
  ls[i] = 2 + z;
  cs[i] = mix(#000000, col, fix(z + 2) / 4);
}

/**
 * Starts the rain. Call once from init().
 * w, h: canvas size in px (pass cv.w, cv.h of the canvas the script draws on).
 * count: drops, 1..64 (default 32). c: colour of the nearest drops (default #66aaff); far ones are dimmer.
 * speed: 1..10 (default 3; 1 drizzle, 10 storm).
 * Cost at 192x64: about 43 steps per drop per frame (32 drops: ~1370 steps, plus your clear(): 776).
 */
export function setup(w: int, h: int, count: int, c: color, speed: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, MAXN);
  col = c;
  base = 4 + clamp(speed, 1, 10) * 4;
  lim = (H + 4) << 8;
  let i = 0;
  while (i < n) { drop(i, true); i++; }
}

/** Moves every drop by dt (ms, clamped to 100); a drop leaving the bottom starts again above the top. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ys[i] += vs[i] * d;
    if (ys[i] > lim) { drop(i, false); }
    i++;
  }
}

/** Draws every drop as a vertical streak ending at its position. Never clears. */
export function paint() {
  let i = 0;
  while (i < n) {
    fill(xs[i], (ys[i] >> 8) - ls[i], 1, ls[i], cs[i]);
    i++;
  }
}
