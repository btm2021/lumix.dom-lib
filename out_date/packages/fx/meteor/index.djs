// fx/meteor 0.1.0: shooting stars: a bright 2x2 head with a tail of up to 16 px (3 brightness steps), slope 1 row per 2 columns.
// After leaving the canvas each one rests a random 0.3..2.1 s. Cost on the card: ~10 steps per tail pixel.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Meteor colour. */
export enum Tint { white, gold, cyan }

let W = 192;
let H = 64;
let n = 3;
let tint = 0;
let tl = 12;
let sp = 3;
let dir = 1;             // 1 right, -1 left
let xs: int[4];          // head, 1/256 px
let ys: int[4];
let vs: int[4];          // 1/256 row per ms
let wt: int[4];          // ms left before it starts (0: flying)

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #604808 : (l == 1 ? #c0a020 : (l == 2 ? #ffd860 : #fff8d0)); }
  if (t == 2) { return l == 0 ? #104050 : (l == 1 ? #3098c0 : (l == 2 ? #80d8f0 : #e8ffff)); }
  return l == 0 ? #484850 : (l == 1 ? #9898a8 : (l == 2 ? #d8d8e8 : #ffffff));
}

function launch(i: int) {
  vs[i] = (4 + rand(3)) * sp;
  ys[i] = (0 - 2 - rand(6)) << 8;
  xs[i] = (dir == 1 ? rand(W * 2 / 3) : W - rand(W * 2 / 3)) << 8;
  wt[i] = 0;
}

/** w, h: canvas size (cv.w, cv.h). count: stars 1..4 (default 3). tintv: Tint. tail: 4..16 px (default 12). speedv: 1..10 (default 3). dirv: 0 right, 1 left. */
export function setup(w: int, h: int, count: int, tintv: int, tail: int, speedv: int, dirv: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 1, 4);
  tint = clamp(tintv, 0, 2);
  tl = clamp(tail, 4, 16);
  sp = clamp(speedv, 1, 10);
  dir = dirv == 1 ? 0 - 1 : 1;
  let i = 0;
  while (i < n) { launch(i); wt[i] = 300 + i * 900 + rand(600); i++; }
}

/** Moves every star by dt (ms, clamped to 100), or counts its rest down. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    if (wt[i] > 0) {
      wt[i] -= d;
      if (wt[i] <= 0) { wt[i] = 0; launch(i); }
    } else {
      ys[i] += vs[i] * d;
      xs[i] += dir * 2 * vs[i] * d;
      if ((ys[i] >> 8) > H + 2 || (xs[i] >> 8) < 0 - tl || (xs[i] >> 8) > W + tl) { wt[i] = 300 + rand(1800); }
    }
    i++;
  }
}

/** Draws every flying star: head, then the tail in three steps. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (wt[i] == 0) {
      let x = xs[i] >> 8;
      let y = ys[i] >> 8;
      fill(x, y, 2, 2, col(tint, 3));
      let k = 1;
      while (k <= tl) {
        pixel(x - dir * k, y - k / 2, col(tint, k <= tl / 3 ? 2 : (k <= tl * 2 / 3 ? 1 : 0)));
        k++;
      }
    }
    i++;
  }
}
