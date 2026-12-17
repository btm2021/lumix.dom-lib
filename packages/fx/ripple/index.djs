// fx/ripple 0.1.0: rings spreading from random spots: an ellipse (height = width / 3) one pixel thick drawn row by row as runs, plus
// a dimmer one 4 px inside; brightness falls from 3 to 0 as it grows. Cost on the card: ~120 steps per ripple per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Ring colour. */
export enum Tint { aqua, white, gold }

let W = 192;
let H = 64;
let n = 2;
let tint = 0;
let rm = 24;
let life = 1600;
let cx: int[4];
let cy: int[4];
let ag: int[4];          // ms since it began; < 0 = waiting

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #202028 : (l == 1 ? #505868 : (l == 2 ? #9098b0 : #e0e8f8)); }
  if (t == 2) { return l == 0 ? #281c08 : (l == 1 ? #604818 : (l == 2 ? #b08c30 : #ffe090)); }
  return l == 0 ? #082830 : (l == 1 ? #20788c : (l == 2 ? #38b0c8 : #a0f0ff));
}

function again(i: int) {
  cx[i] = rm + rand(max(1, W - 2 * rm));
  cy[i] = 10 + rand(max(1, H - 20));
  ag[i] = 0 - rand(1200);
}

// one elliptical ring of half width rx (>= 1) in colour c: rows 0..ry mirrored four ways, each row a run
function ring(x: int, y: int, rx: int, c: color) {
  let ry = (rx + 2) / 3;
  let a = rx * rx * ry * ry;
  let xo = rx;
  let xp = rx;
  let r = 0;
  while (r <= ry) {
    while (xo * xo * ry * ry + r * r * rx * rx > a) { xo--; }
    let wd = xp - xo + 1;
    fill(x + xo, y + r, wd, 1, c);
    fill(x - xp, y + r, wd, 1, c);
    if (r > 0) {
      fill(x + xo, y - r, wd, 1, c);
      fill(x - xp, y - r, wd, 1, c);
    }
    xp = xo;
    r++;
  }
}

/** w, h: canvas size (cv.w, cv.h). count: ripples 1..4 (default 2). tintv: Tint. size: widest half width 8..30 px (default 24). speedv: 1..10 (default 3). */
export function setup(w: int, h: int, count: int, tintv: int, size: int, speedv: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 1, 4);
  tint = clamp(tintv, 0, 2);
  rm = clamp(size, 8, 30);
  life = 4800 / clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { again(i); ag[i] = 0 - i * 800 - rand(300); i++; }
}

/** Ages every ripple by dt (ms, clamped to 100); a finished one moves to a new spot after a short rest. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ag[i] += d;
    if (ag[i] >= life) { again(i); }
    i++;
  }
}

/** Draws every ripple that has begun: the outer ring, then the inner one 4 px in. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (ag[i] >= 0) {
      let r = 2 + (rm - 2) * ag[i] / life;
      let l = 3 - ag[i] * 4 / life;
      ring(cx[i], cy[i], r, col(tint, l));
      if (r > 6) { ring(cx[i], cy[i], r - 4, col(tint, l > 0 ? l - 1 : 0)); }
    }
    i++;
  }
}
