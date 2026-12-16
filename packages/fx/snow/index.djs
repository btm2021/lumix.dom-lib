// fx/snow 1.0.0: snowflakes drifting down with a sine sway. Technique: per-flake phase (fix degrees) fed to sin(),
// three depth layers (near flakes are 2x2, faster, brighter, sway wider), optional steady wind.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// paint() never clears: it is an overlay. Draw a background (a bg/* package or clear()) before it.

const MAXN = 64;

let W = 192;
let H = 64;
let n = 24;
let col: color = #ffffff;
let wind = 0;            // 1/256 px per ms, sideways
let lim = 0;             // (H + 2) in 1/256 px
let xs: int[64];         // 1/256 px, x without sway
let ys: int[64];         // 1/256 px
let vs: int[64];         // 1/256 px per ms
let ph: fix[64];         // sway phase, degrees
let ws: fix[64];         // sway speed, degrees per ms
let am: int[64];         // sway amplitude, px
let sz: int[64];         // 1 or 2 px
let cs: color[64];
let sx: int[64];         // x to draw (computed in step, paint only reads)

function flake(i: int, anywhere: bool) {
  let z = rand(3);
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 2 - rand(6)) << 8;
  vs[i] = 3 + z * 3 + rand(3);
  ph[i] = fix(rand(360));
  ws[i] = fix(60 + rand(80)) / 1000;
  am[i] = 1 + z;
  sz[i] = z == 2 ? 2 : 1;
  cs[i] = mix(#000000, col, fix(z + 2) / 4);
  sx[i] = xs[i] >> 8;
}

/**
 * Starts the snowfall. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). count: flakes, 1..64 (default 20).
 * c: colour of the nearest flakes (default #ffffff). windv: -10..10 sideways drift (default 0; > 0 to the right).
 * Cost at 192x64: about 80 steps per flake per frame (20 flakes: ~1600 steps, plus your clear(): 776).
 */
export function setup(w: int, h: int, count: int, c: color, windv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, MAXN);
  col = c;
  wind = clamp(windv, -10, 10) * 2;
  lim = (H + 2) << 8;
  let i = 0;
  while (i < n) { flake(i, true); i++; }
}

/** Moves and sways every flake by dt (ms, clamped to 100); flakes leaving the bottom start again at the top. */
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
    sx[i] = (xs[i] >> 8) + int(sin(ph[i]) * am[i]);
    if (ys[i] > lim) { flake(i, false); }
    i++;
  }
}

/** Draws every flake (1x1 far, 2x2 near). Never clears. */
export function paint() {
  let i = 0;
  while (i < n) {
    fill(sx[i], ys[i] >> 8, sz[i], sz[i], cs[i]);
    i++;
  }
}
