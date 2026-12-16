// fx/fire 1.0.0: flames rising from the bottom edge. Technique: a 1-D heat field (one value per column of `cell`
// px) driven by random sparks and smoothed with its neighbours every frame; each column is painted as four
// non-overlapping bands (background, red, orange, yellow core) whose heights follow its heat.
// This effect PAINTS EVERY PIXEL of the canvas (no clear() needed; it is a background, not an overlay).
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXC = 64;

let W = 192;
let H = 64;
let cw = 12;             // column width, px
let nc = 16;             // columns
let hmax = 48;           // tallest flame, px
let bg: color = #000000;
let c1: color = #b01000;
let c2: color = #ff6a00;
let c3: color = #ffd040;
let tick = 0;            // ms since the last heat update
let ht: int[64];         // heat 0..1024 per column

/**
 * Starts the fire. Call once from init().
 * w, h: canvas size in px (cv.w, cv.h). height: flame height in % of h, 10..100 (default 75).
 * cell: column width in px, 4..16 (default 12; smaller is finer and costs more: ~65 steps per column).
 * c: background colour above the flames (default #000000).
 * Cost at 192x64 with cell 12: about 2400 steps on the frames the heat moves (every 40 ms), ~50 on the others, all pixels included (no clear() needed).
 */
export function setup(w: int, h: int, height: int, cell: int, c: color) {
  W = max(1, w);
  H = max(1, h);
  cw = clamp(cell, 4, 16);
  nc = min(MAXC, (W + cw - 1) / cw);
  hmax = H * clamp(height, 10, 100) / 100;
  bg = c;
  let i = 0;
  while (i < nc) { ht[i] = 300 + rand(600); i++; }
}

/** Every 40 ms: each column relaxes towards 5/8 of its smoothed neighbourhood plus a random push (one pass, in
 * place), with an occasional spark. */
export function step(dt: time) {
  tick += clamp(int(dt), 0, 100);
  if (tick < 40) { return; }
  tick = 0;
  let l = ht[0];
  let i = 0;
  while (i < nc) {
    let c = ht[i];
    let v = ((l + c * 2 + ht[min(nc - 1, i + 1)]) * 5 >> 5) + rand(420);
    if (rand(6) == 0) { v += 260; }
    l = c;
    ht[i] = clamp(v, 100, 1024);
    i++;
  }
}

/** Paints every column top to bottom: background, red, orange, yellow. Covers the whole canvas. */
export function paint() {
  let i = 0;
  while (i < nc) {
    let x = i * cw;
    let f = hmax * ht[i] >> 10;          // flame height of this column
    let r = H - f;
    let o = H - f * 2 / 3;
    let y = H - f / 3;
    fill(x, 0, cw, r, bg);
    fill(x, r, cw, o - r, c1);
    fill(x, o, cw, y - o, c2);
    fill(x, y, cw, H - y, c3);
    i++;
  }
}
