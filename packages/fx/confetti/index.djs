// fx/confetti 1.0.0: coloured paper pieces falling with gravity, air drag and a flutter. Technique: ballistic
// particles (velocity + gravity, clamped to a terminal speed), random sideways kicks, a six-colour palette, and a
// flip between a 2x1 and a 1x2 shape on each piece's own timer.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().
// paint() never clears: it is an overlay. Draw a background (a bg/* package or clear()) before it.

const MAXN = 48;

let W = 192;
let H = 64;
let n = 24;
let grav = 2;            // 1/256 px per ms per 16 ms
let vmax = 40;           // terminal speed, 1/256 px per ms
let xs: int[48];         // 1/256 px
let ys: int[48];
let vx: int[48];         // 1/256 px per ms
let vy: int[48];
let fl: int[48];         // flutter phase offset, ms
let fp: int[48];         // flutter period, ms
let cs: color[48];
let tm = 0;              // ms since setup (drives the flutter)

function piece(i: int, anywhere: bool) {
  xs[i] = rand(W) << 8;
  ys[i] = anywhere ? rand(H) << 8 : (0 - 2 - rand(H / 2)) << 8;
  vx[i] = rand(41) - 20;
  vy[i] = rand(vmax);
  fp[i] = 120 + rand(200);
  fl[i] = rand(fp[i]);
  let k = rand(6);
  cs[i] = k == 0 ? #ff3b30 : k == 1 ? #ffcc00 : k == 2 ? #34c759 : k == 3 ? #0a84ff : k == 4 ? #ff2d92 : #ffffff;
}

/**
 * Starts the confetti shower. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). count: pieces, 1..48 (default 20).
 * speed: 1..10 fall speed (default 4). Colours: red, yellow, green, blue, pink, white.
 * Cost at 192x64: about 55 steps per piece per frame (20 pieces: ~1500 steps, plus your clear(): 776).
 */
export function setup(w: int, h: int, count: int, speed: int) {
  W = max(2, w);
  H = max(2, h);
  n = clamp(count, 1, MAXN);
  let s = clamp(speed, 1, 10);
  grav = 1 + s / 3;
  vmax = 12 + s * 7;
  let i = 0;
  while (i < n) { piece(i, true); i++; }
}

/** Integrates every piece over dt (ms, clamped to 100): gravity, drag to the terminal speed, sideways kicks.
 * A piece that leaves the bottom starts again above the top; one that drifts sideways off the canvas is clipped. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let g = grav * d / 16;
  let lim = (H + 2) << 8;
  tm = (tm + d) & 0xFFFFF;
  let i = 0;
  while (i < n) {
    vy[i] = min(vy[i] + g, vmax);
    if (rand(16) == 0) { vx[i] = clamp(vx[i] + rand(17) - 8, -24, 24); }
    xs[i] += vx[i] * d;
    ys[i] += vy[i] * d;
    if (ys[i] > lim) { piece(i, false); }
    i++;
  }
}

/** Draws every piece as a 2x1 or 1x2 rectangle in its colour. Never clears. */
export function paint() {
  let i = 0;
  while (i < n) {
    if ((tm + fl[i]) % fp[i] * 2 < fp[i]) { fill(xs[i] >> 8, ys[i] >> 8, 2, 1, cs[i]); } else { fill(xs[i] >> 8, ys[i] >> 8, 1, 2, cs[i]); }
    i++;
  }
}
