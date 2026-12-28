// fx/scanline 0.1.0: a bright row moving down (or up for a negative speed) with a trail of rows that fade out behind it; full rows,
// so the cost on the card is about 15 steps per row per frame.
// The canvas is opaque (black inside): put it behind the content. Draws only the effect pixels, never clears.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Line colour. */
export enum Tint { green, cyan, amber }

let W = 192;
let H = 64;
let tint = 0;
let tr = 6;
let v = 16;              // 1/256 row per ms, signed
let yq = 0;              // head row, 1/256

function col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #082830 : (l == 1 ? #186878 : (l == 2 ? #40c0d8 : #90f0ff)); }
  if (t == 2) { return l == 0 ? #2a1804 : (l == 1 ? #704010 : (l == 2 ? #d89020 : #f0c870)); }
  return l == 0 ? #0a2a0a : (l == 1 ? #186018 : (l == 2 ? #40c040 : #80f080));
}

/** w, h: canvas size (cv.w, cv.h). tintv: Tint. trail: 1..12 rows (default 6). speedv: -10..10, rows per second / 4 (default 4; < 0 moves up). */
export function setup(w: int, h: int, tintv: int, trail: int, speedv: int) {
  W = max(1, w);
  H = max(1, h);
  tint = clamp(tintv, 0, 2);
  tr = clamp(trail, 1, 12);
  v = clamp(speedv, -10, 10) * 4;
  yq = v >= 0 ? 0 : (H - 1) << 8;
}

/** Moves the line by dt (ms, clamped to 100); past the far edge plus the trail it starts again at the near one. */
export function step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  yq += v * d;
  if (v >= 0) { if (yq > (H + tr) << 8) { yq = 0 - 256; } } else { if (yq < (0 - tr) << 8) { yq = H << 8; } }
}

/** Draws the trail rows, then the head row. */
export function paint() {
  let y = yq >> 8;
  let k = tr;
  while (k >= 1) {
    fill(0, v >= 0 ? y - k : y + k, W, 1, col(tint, 2 - (k - 1) * 3 / tr));
    k--;
  }
  fill(0, y, W, 1, col(tint, 3));
}
