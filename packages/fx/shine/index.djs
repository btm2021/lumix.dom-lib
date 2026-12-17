// fx/shine 0.1.0: a diagonal glint: a wide dim stripe and a thin bright one behind it, leaning 1 px per 2 rows, drawn in
// 2-row steps. Gliding left to right, then resting for `pause` ms. Cost on the card: ~100 steps per frame while it moves.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Light colour. */
export enum Tint { white, gold, cyan }

let W = 192;
let H = 64;
let bw = 6;
let tint = 0;
let v = 16;              // 1/256 px per ms
let rest = 1500;
let xq = 0;              // x of the stripe at the top row, 1/256 px
let wait = 0;
let on = 0;

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #302006 : (l == 1 ? #806018 : #ffe080); }
  if (t == 2) { return l == 0 ? #0a2838 : (l == 1 ? #2880a0 : #c0f4ff); }
  return l == 0 ? #303030 : (l == 1 ? #808080 : #ffffff);
}

/** w, h: canvas size (cv.w, cv.h). widthv: stripe width 2..14 px (default 6). tintv: Tint. speedv: 1..10 (default 4). pause: ms between glints 0..10000 (default 1500). */
export function setup(w: int, h: int, widthv: int, tintv: int, speedv: int, pause: int) {
  W = max(1, w);
  H = max(1, h);
  bw = clamp(widthv, 2, 14);
  tint = clamp(tintv, 0, 2);
  v = clamp(speedv, 1, 10) * 4;
  rest = clamp(pause, 0, 10000);
  xq = (0 - bw - 4 - H / 2) << 8;
  on = 1;
}

/** Moves the glint by dt (ms, clamped to 100), or counts the pause down. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  if (on == 1) {
    xq += v * d;
    if (xq > W << 8) { on = 0; wait = rest; }
  } else {
    wait -= d;
    if (wait <= 0) { on = 1; xq = (0 - bw - 4 - H / 2) << 8; }
  }
}

/** Draws the two stripes in 2-row steps, each step one pixel further right than the one above. */
export function paint() {
  if (on == 0) { return; }
  let x = xq >> 8;
  let r = 0;
  while (r < H / 2) {
    fill(x + r, r * 2, bw, 2, col(tint, 0));
    fill(x + r + bw + 1, r * 2, 2, 2, col(tint, 2));
    fill(x + r + bw, r * 2, 1, 2, col(tint, 1));
    r++;
  }
}
