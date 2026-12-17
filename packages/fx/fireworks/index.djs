// fx/fireworks 0.1.0: bursts of 16 rays: each ray is a spark at radius R with a dimmer one behind it; R grows with an ease-out,
// the ring sags a little as it fades (4 steps), then the burst waits 0..1.5 s and goes off elsewhere. Cost on the card: ~100 steps
// per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour set: three families per set. */
export enum Tint { festive, warm, cool }

let W = 192;
let H = 64;
let n = 2;
let tint = 0;
let rm = 18;
let life = 1200;
let cx: int[4];
let cy: int[4];
let ag: int[4];          // ms since the burst; < 0 = still waiting
let cc: byte[4];         // colour family 0..2 of the burst
let rx: int[16];         // ray directions, Q8
let ry: int[16];

// 8 families (gold, red, blue, orange, pale gold, cyan, violet, white) x brightness 0..3
function pal(f: int, l: int): color {
  if (f == 0) { return l == 0 ? #402c08 : (l == 1 ? #805818 : (l == 2 ? #d8a030 : #fff0b0)); }
  if (f == 1) { return l == 0 ? #400c10 : (l == 1 ? #801828 : (l == 2 ? #e03850 : #ffb0b8)); }
  if (f == 2) { return l == 0 ? #082040 : (l == 1 ? #104880 : (l == 2 ? #3090e0 : #b0e0ff)); }
  if (f == 3) { return l == 0 ? #401808 : (l == 1 ? #803010 : (l == 2 ? #e06820 : #ffc890)); }
  if (f == 4) { return l == 0 ? #403818 : (l == 1 ? #807030 : (l == 2 ? #d8c870 : #fff8d8)); }
  if (f == 5) { return l == 0 ? #083038 : (l == 1 ? #106070 : (l == 2 ? #30c0d0 : #c0ffff)); }
  if (f == 6) { return l == 0 ? #281048 : (l == 1 ? #502090 : (l == 2 ? #9050e0 : #e0c0ff)); }
  return l == 0 ? #303038 : (l == 1 ? #686878 : (l == 2 ? #b8b8d0 : #ffffff));
}

// colour of family c (0..2) of the set t, brightness l
function col(t: int, c: int, l: int): color {
  if (t == 1) { return pal(c == 0 ? 0 : (c == 1 ? 3 : 4), l); }
  if (t == 2) { return pal(5 + c, l); }
  return pal(c, l);
}

function again(i: int) {
  cx[i] = 24 + rand(max(1, W - 48));
  cy[i] = 10 + rand(max(1, H - 26));
  cc[i] = rand(3);
  ag[i] = 0 - rand(1500);
}

/** w, h: canvas size (cv.w, cv.h). count: bursts at once 1..4 (default 2). tintv: Tint. size: radius 8..28 px (default 18). speedv: 1..10 (default 3). */
export function setup(w: int, h: int, count: int, tintv: int, size: int, speedv: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 1, 4);
  tint = clamp(tintv, 0, 2);
  rm = clamp(size, 8, 28);
  life = 3600 / clamp(speedv, 1, 10);
  let k = 0;
  while (k < 16) {
    rx[k] = int(sin(fix(k * 45 / 2 + 90)) * 256);
    ry[k] = int(sin(fix(k * 45 / 2)) * 256);
    k++;
  }
  let i = 0;
  while (i < n) { again(i); ag[i] = 0 - i * 700 - rand(400); i++; }
}

/** Ages every burst by dt (ms, clamped to 100); a finished one is moved and delayed. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  let i = 0;
  while (i < n) {
    ag[i] += d;
    if (ag[i] >= life) { again(i); }
    i++;
  }
}

/** Draws every burst that has started: 16 sparks plus 16 dimmer ones behind them. */
export function paint() {
  let i = 0;
  while (i < n) {
    if (ag[i] >= 0) {
      let q = ag[i] * 256 / life;
      let e = 256 - (256 - q) * (256 - q) / 256;
      let r = rm * e / 256;
      let sag = q * q * rm / 6 >> 16;
      let l = q < 100 ? 3 : (q < 170 ? 2 : (q < 220 ? 1 : 0));
      let k = 0;
      while (k < 16) {
        pixel(cx[i] + (rx[k] * r >> 8), cy[i] + (ry[k] * r >> 8) + sag, col(tint, cc[i], l));
        pixel(cx[i] + (rx[k] * r * 3 >> 10), cy[i] + (ry[k] * r * 3 >> 10) + sag, col(tint, cc[i], l > 0 ? l - 1 : 0));
        k++;
      }
    }
    i++;
  }
}
