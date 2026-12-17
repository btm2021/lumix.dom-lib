// bg/bokeh 0.1.0: soft glowing discs (bokeh) rising slowly and breathing, on black. Three sizes (8, 12, 16 px, rounded
// squares, the bigger ones with a brighter core); each disc breathes between three brightness levels on its own phase.
// State moves in 40 ms ticks, so draw() runs at most 25 times a second. Deterministic for a given seed.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

const MAXN = 16;

/** Colour family. */
export enum Tone { warm, cool, rose }

let W = 192;
let H = 64;
let n = 10;
let tone = 0;
let sp = 3;
let acc = 0;             // ms not yet turned into a tick
let tk = 0;              // ticks, wrapped at 96
let xs: int[16];         // 1/256 px (top-left)
let ys: int[16];
let vx: int[16];         // 1/256 px per tick
let vy: int[16];
let sz: byte[16];        // 0..2: 8, 12, 16 px
let ph: int[16];         // breathing phase 0..47

// colour of brightness l (0..3) in tone t: constants only (card canvas)
function bk_col(t: int, l: int): color {
  if (t == 1) { return l == 0 ? #0a2830 : (l == 1 ? #145868 : (l == 2 ? #1c8498 : #30b0c8)); }
  if (t == 2) { return l == 0 ? #301030 : (l == 1 ? #682468 : (l == 2 ? #a03c98 : #d060c0)); }
  return l == 0 ? #34200a : (l == 1 ? #70400f : (l == 2 ? #b06c18 : #e8a030));
}

function launch(i: int, low: bool) {
  sz[i] = rand(3);
  xs[i] = rand(W) << 8;
  ys[i] = low ? (H + rand(8)) << 8 : rand(H) << 8;
  vy[i] = 0 - (sp * 4 + rand(sp * 4 + 1));
  vx[i] = rand(9) - 4;
  ph[i] = rand(48);
}

/**
 * w, h: canvas size (cv.w, cv.h). count: discs 3..16 (default 10). tonev: Tone (0 warm, 1 cool, 2 rose; default 0).
 * speed: 1..10, how fast they rise (default 3, about 2 px a second).
 */
export function setup(w: int, h: int, count: int, tonev: int, speed: int) {
  W = max(8, w);
  H = max(8, h);
  n = clamp(count, 3, MAXN);
  tone = clamp(tonev, 0, 2);
  sp = clamp(speed, 1, 10);
  let i = 0;
  while (i < n) { launch(i, false); i++; }
}

/** Moves every disc by the 40 ms ticks in dt; a disc that left the top starts again below the canvas. */
export function step(dt: time) {
  acc += clamp(int(dt), 0, 100);
  if (acc < 40) { return; }
  let k = acc / 40;
  acc -= k * 40;
  tk = (tk + k) % 96;
  let i = 0;
  while (i < n) {
    xs[i] += vx[i] * k;
    ys[i] += vy[i] * k;
    if (ys[i] < (0 - 20) << 8) { launch(i, true); }
    i++;
  }
}

/** Draws every disc (rounded square) at its brightness; the canvas starts black. */
export function paint() {
  let i = 0;
  while (i < n) {
    let s = 8 + sz[i] * 4;
    let x = xs[i] >> 8;
    let y = ys[i] >> 8;
    let q = (tk / 2 + ph[i]) % 48;
    let l = q < 24 ? q / 8 : (47 - q) / 8;
    fill(x + 2, y, s - 4, s, bk_col(tone, l));
    fill(x, y + 2, s, s - 4, bk_col(tone, l));
    if (sz[i] > 0) { fill(x + 4, y + 4, s - 8, s - 8, bk_col(tone, l + 1)); }
    i++;
  }
}
