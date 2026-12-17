// bg/lava 0.1.0: lava-lamp blobs on black. Each blob (a rounded square in three nested shades, the middle brighter) rises
// and sinks on a sine over the full height and wanders sideways a little; blobs run at one, two or three cycles per period
// with their own phases, so the picture repeats exactly once per period. The phase is a whole degree (360 per period), so
// draw() runs at most 360 times a period. Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 6;

/** Colour family. */
export enum Tone { lava, aqua, pink }

let W = 192;
let H = 64;
let n = 4;
let tone = 0;
let per = 24000;
let sz = 18;
let tm = 0;
let ph = 0;              // 0..359
let bx: int[6];          // base column of each blob (px)

function lv_col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #08302c : (l == 1 ? #106058 : (l == 2 ? #18a090 : #60e8c8)); }
  if (t == 2) { return l == 0 ? #2c0c3c : (l == 1 ? #601470 : (l == 2 ? #b030a0 : #f070c8)); }
  return l == 0 ? #3c0e08 : (l == 1 ? #7c2410 : (l == 2 ? #c04c18 : #f08c30));
}

function blob(x: int, y: int, s: int, c: color) {
  fill(x + 3, y, s - 6, s, c);
  fill(x, y + 3, s, s - 6, c);
  fill(x + 1, y + 1, s - 2, s - 2, c);
}

/**
 * w, h: canvas size (cv.w, cv.h). count: blobs 2..6 (default 4). tonev: Tone (0 lava, 1 aqua, 2 pink; default 0).
 * period: ms for one picture cycle 8000..60000 (default 24000). size: blob size in px 8..24 (default 18).
 */
export function setup(w: int, h: int, count: int, tonev: int, period: int, size: int) {
  W = max(32, w);
  H = max(24, h);
  n = clamp(count, 2, MAXN);
  tone = clamp(tonev, 0, 2);
  per = clamp(period, 8000, 60000);
  sz = clamp(size, 8, 24);
  let i = 0;
  while (i < n) { bx[i] = (i * 2 + 1) * W / (n * 2) - sz / 2; i++; }
}

/** Advances the cycle by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  ph = tm * 360 / per;
}

/** Draws every blob: outer shade, middle shade, bright core. */
export function paint() {
  let i = 0;
  while (i < n) {
    let a = ph * (1 + i % 3) + i * 61;
    let x = bx[i] + int(sin(fix(a * 2 + 90)) * 10);
    let y = H / 2 - sz / 2 + int(sin(fix(a)) * (H / 2 - sz / 2));
    blob(x, y, sz, lv_col(tone, 0));
    blob(x + 2, y + 2, sz - 4, lv_col(tone, 1));
    if (sz >= 12) { blob(x + 4, y + 4, sz - 8, lv_col(tone, 2)); }
    if (sz >= 16) { fill(x + sz / 2 - 1, y + sz / 2 - 1, 2, 2, lv_col(tone, 3)); }
    i++;
  }
}
