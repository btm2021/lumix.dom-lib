// fx/sweep 0.1.0: a vertical bar of light with soft edges (4 brightness levels) sweeping left to right, then resting for
// `pause` ms. Nothing is drawn while it rests. Cost on the card: ~10 steps per bar column per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Light colour. */
export enum Tint { white, gold, cyan }

let W = 192;
let H = 64;
let bw = 9;              // half width, px
let tint = 0;
let v = 16;              // 1/256 px per ms
let rest = 1500;
let xq = 0;              // centre, 1/256 px
let wait = 0;            // ms left of the pause
let on = 0;              // 1 while the bar is on the canvas

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #281c04 : (l == 1 ? #604410 : (l == 2 ? #886820 : #d8b860)); }
  if (t == 2) { return l == 0 ? #082030 : (l == 1 ? #185070 : (l == 2 ? #408ca8 : #90d8f0)); }
  return l == 0 ? #181818 : (l == 1 ? #383838 : (l == 2 ? #707070 : #c8c8c8));
}

/** w, h: canvas size (cv.w, cv.h). widthv: bar width 3..21 px (default 9). tintv: Tint. speedv: 1..10 (default 4). pause: ms between sweeps 0..10000 (default 1500). */
export function setup(w: int, h: int, widthv: int, tintv: int, speedv: int, pause: int) {
  W = max(1, w);
  H = max(1, h);
  bw = clamp(widthv, 3, 21) / 2;
  tint = clamp(tintv, 0, 2);
  v = clamp(speedv, 1, 10) * 4;
  rest = clamp(pause, 0, 10000);
  xq = (0 - bw - 1) << 8;
  on = 1;
}

/** Moves the bar by dt (ms, clamped to 100), or counts the pause down. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (on == 1) {
    xq += v * d;
    if (xq > (W + bw + 1) << 8) { on = 0; wait = rest; }
  } else {
    wait -= d;
    if (wait <= 0) { on = 1; xq = (0 - bw - 1) << 8; }
  }
}

/** Draws the bar column by column: brightest in the middle. */
export function paint() {
  if (on == 0) { return; }
  let x = xq >> 8;
  let k = 0 - bw;
  while (k <= bw) {
    let a = k < 0 ? 0 - k : k;
    fill(x + k, 0, 1, H, col(tint, 3 - a * 4 / (bw + 1)));
    k++;
  }
}
