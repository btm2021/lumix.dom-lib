// bg/stars 2.0.0: a parallax star field scrolling sideways. Three depth layers move at 1x, 2x and 4x the base speed
// (near stars brighter), positions in 1/256 px wrapped around the canvas width; every eighth star twinkles on its own
// period. Deterministic for a given seed.
// 2.0.0: runs on the card (script VM). Card canvases draw constant colours only, so the free colours of 1.0.0 became
// a tint (white, warm, cold) and a sky (off, night, navy, black). sky = off draws only the stars: put the sky colour
// on the element under the canvas (a static background costs nothing per frame).
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 64;

/** Sky behind the stars: black is the cheapest (no clear()). */
export enum Sky { black, night, navy }

/** Colour family of the stars. */
export enum Tint { white, warm, cold }

let W = 192;
let H = 64;
let n = 40;
let sky = 0;
let tint = 0;
let tm = 0;              // ms since setup, wrapped
let speed = 4;           // 1/256 px per ms of the far layer (signed: < 0 moves left)
let xs: int[64];         // 1/256 px
let ys: int[64];
let vs: int[64];
let zs: byte[64];        // depth 0 (far) .. 2 (near)
let tw: int[64];         // twinkle period, ms (0: steady)
let ox: int[64];         // where each star was drawn last (px), for the black sky
let oy: int[64];

// colour of a star of depth z (0..2) in tint t: constants only (card canvas)
function star_col(t: int, z: int): color {
  if (t == 1) { return z == 0 ? #403018 : (z == 1 ? #a08040 : #ffd890); }
  if (t == 2) { return z == 0 ? #182840 : (z == 1 ? #4070a0 : #a0d8ff); }
  return z == 0 ? #303030 : (z == 1 ? #909090 : #ffffff);
}

/**
 * Starts the star field. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). count: stars, 1..64 (default 40). tint: Tint (0 white, 1 warm, 2 cold;
 * default 0). skyv: Sky (0 black, 1 night #000010, 2 navy #000830; default 0).
 * speedv: -10..10, sideways scroll (default -2: slowly to the left; 0 = still, twinkle only).
 * Cost on the card: ~2 steps per star, + 768 with a sky at 192x64 (black sky, 40 stars: ~160 steps per frame).
 */
export function setup(w: int, h: int, count: int, tintv: int, skyv: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  n = clamp(count, 1, MAXN);
  tint = clamp(tintv, 0, 2);
  sky = clamp(skyv, 0, 2);
  speed = clamp(speedv, -10, 10) * 2;
  let i = 0;
  while (i < n) {
    let z = rand(3);
    xs[i] = rand(W) << 8;
    ys[i] = rand(H);
    vs[i] = speed * (1 << z);
    zs[i] = z;
    tw[i] = i % 8 == 0 ? 600 + rand(900) : 0;
    ox[i] = xs[i] >> 8;
    oy[i] = ys[i];
    i++;
  }
}

/** Scrolls every star by dt (ms, clamped to 100), wrapping around the canvas width. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  tm = (tm + d) & 0xFFFFF;
  if (speed == 0) { return; }
  let wm = W << 8;
  let i = 0;
  while (i < n) {
    ox[i] = xs[i] >> 8;
    xs[i] += vs[i] * d;
    if (xs[i] < 0) { xs[i] += wm; } else if (xs[i] >= wm) { xs[i] -= wm; }
    i++;
  }
}

/**
 * Fills the sky (black sky: blacks out the last position of each star instead), then draws every star; a twinkling
 * star is off during the second half of its period.
 */
export function paint() {
  let i = 0;
  if (sky == 1) { clear(#000010); } else if (sky == 2) { clear(#000830); } else {
    while (i < n) { pixel(ox[i], oy[i], #000000); i++; }
    i = 0;
  }
  while (i < n) {
    if (tw[i] == 0 || tm % tw[i] * 2 < tw[i]) { pixel(xs[i] >> 8, ys[i], star_col(tint, zs[i])); }
    i++;
  }
}
