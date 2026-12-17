// fx/fireflies 0.1.0: fireflies wandering on slow closed loops (sine in x and y) and pulsing dim / mid / bright; at the peak a
// cross of 5 px. Cost on the card: ~50 steps per firefly per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Light colour. */
export enum Tint { lime, amber, blue }

let W = 192;
let H = 64;
let n = 16;
let tint = 0;
let sp = 2;
let bx: int[24];         // centre of the loop, px
let by: int[24];
let ax: int[24];         // loop radius, px
let ay: int[24];
let px: fix[24];         // phases, degrees
let py: fix[24];
let pp: fix[24];         // pulse phase
let wx: fix[24];         // speeds, degrees per ms
let wy: fix[24];
let wp: fix[24];
let sx: int[24];
let sy: int[24];

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #503010 : (k == 1 ? #c08020 : #ffd070); }
  if (t == 2) { return k == 0 ? #103050 : (k == 1 ? #3080d0 : #a0e0ff); }
  return k == 0 ? #305010 : (k == 1 ? #90c030 : #e8ff80);
}

/** w, h: canvas size (cv.w, cv.h). count: fireflies 1..24 (default 16). tintv: Tint. speedv: 1..10 (default 2). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 1, 24);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) {
    bx[i] = rand(W);
    by[i] = 4 + rand(max(1, H - 8));
    ax[i] = 6 + rand(14);
    ay[i] = 2 + rand(6);
    px[i] = fix(rand(360));
    py[i] = fix(rand(360));
    pp[i] = fix(rand(360));
    wx[i] = fix((8 + rand(12)) * sp) / 1000;
    wy[i] = fix((10 + rand(14)) * sp) / 1000;
    wp[i] = fix(60 + rand(100)) / 1000;
    sx[i] = bx[i];
    sy[i] = by[i];
    i++;
  }
}

/** Moves every firefly along its loop by dt (ms, clamped to 100). */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    px[i] += wx[i] * d;
    py[i] += wy[i] * d;
    pp[i] += wp[i] * d;
    if (px[i] >= 360.0) { px[i] -= 360.0; }
    if (py[i] >= 360.0) { py[i] -= 360.0; }
    if (pp[i] >= 360.0) { pp[i] -= 360.0; }
    sx[i] = bx[i] + int(sin(px[i]) * ax[i]);
    sy[i] = by[i] + int(sin(py[i]) * ay[i]);
    i++;
  }
}

/** Draws every firefly: a dot (dim, mid) or at the peak a bright dot with a dim cross. */
export function paint() {
  let i = 0;
  while (i < n) {
    let s = sin(pp[i]);
    if (s > 0.5) {
      fill(sx[i] - 1, sy[i], 3, 1, col(tint, 1));
      fill(sx[i], sy[i] - 1, 1, 3, col(tint, 1));
      pixel(sx[i], sy[i], col(tint, 2));
    } else if (s > -0.3) { pixel(sx[i], sy[i], col(tint, 1)); } else { pixel(sx[i], sy[i], col(tint, 0)); }
    i++;
  }
}
