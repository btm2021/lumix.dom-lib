// fx/twinkle 0.1.0: sparkles at random spots: each fades up over a few steps to a bright plus (centre + 4 neighbours), fades
// down and moves to a new spot. Cost on the card: ~30 steps per sparkle per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Sparkle colours. */
export enum Tint { white, gold, cyan }

let W = 192;
let H = 64;
let n = 24;
let tint = 0;
let sp = 3;
let xs: int[32];
let ys: int[32];
let ag: int[32];         // age, ms
let pr: int[32];         // period, ms

function col(t: int, k: int): color {
  if (t == 1) { return k == 0 ? #403010 : (k == 1 ? #a88830 : #ffe890); }
  if (t == 2) { return k == 0 ? #103040 : (k == 1 ? #3890b8 : #b0f0ff); }
  return k == 0 ? #404040 : (k == 1 ? #a0a0a0 : #ffffff);
}

function spark(i: int, first: bool) {
  xs[i] = 1 + rand(max(1, W - 2));
  ys[i] = 1 + rand(max(1, H - 2));
  pr[i] = (1000 + rand(1200)) * 3 / sp;
  ag[i] = first ? rand(pr[i]) : 0;
}

/** w, h: canvas size (cv.w, cv.h). count: sparkles 1..32 (default 24). tintv: Tint. speedv: 1..10 (default 3; higher = faster). */
export function setup(w: int, h: int, count: int, tintv: int, speedv: int) {
  W = max(3, w);
  H = max(3, h);
  n = clamp(count, 1, 32);
  tint = clamp(tintv, 0, 2);
  sp = clamp(speedv, 1, 10);
  let i = 0;
  while (i < n) { spark(i, true); i++; }
}

/** Ages every sparkle by dt (ms, clamped to 100); a finished one moves to a new spot. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ag[i] += d;
    if (ag[i] >= pr[i]) { spark(i, false); }
    i++;
  }
}

/** Draws every sparkle: dim dot, mid dot, then a bright plus at the peak. */
export function paint() {
  let i = 0;
  while (i < n) {
    let q = ag[i] * 6 / pr[i];
    let k = q < 3 ? q : 5 - q;
    if (k == 2) {
      fill(xs[i] - 1, ys[i], 3, 1, col(tint, 1));
      fill(xs[i], ys[i] - 1, 1, 3, col(tint, 1));
      pixel(xs[i], ys[i], col(tint, 2));
    } else { pixel(xs[i], ys[i], col(tint, k)); }
    i++;
  }
}
