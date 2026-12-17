// bg/breathe 0.1.0: a grid of dots that breathe (five brightness levels) in a wave travelling diagonally across the
// grid, on black. The phase is one of 40 steps per breath, so draw() runs 40 times per period at most.
// Contract: setup(w, h, ...) once from init(), step(dt) from update(), paint() from draw().

/** Colour family. */
export enum Tone { cyan, amber, violet }

let cols = 16;
let rows = 5;
let pitch = 12;
let dot = 3;
let ox = 0;              // grid origin (px), centred
let oy = 0;
let tone = 0;
let per = 4000;
let tm = 0;              // ms inside the breath
let ph = 0;              // 0..39

// colour of brightness l (1..4) in tone t: constants only (card canvas)
function br_col(t: int, l: int): color {
  if (t == 1) { return l == 1 ? #382000 : (l == 2 ? #704000 : (l == 3 ? #c07810 : #ffc850)); }
  if (t == 2) { return l == 1 ? #280840 : (l == 2 ? #501080 : (l == 3 ? #9030c8 : #e080ff)); }
  return l == 1 ? #003040 : (l == 2 ? #006878 : (l == 3 ? #20a8b8 : #90f0f0));
}

/**
 * w, h: canvas size (cv.w, cv.h). tonev: Tone (0 cyan, 1 amber, 2 violet; default 0). pitch: distance between dots in px
 * 8..24 (default 12). dotv: dot size in px 2..6 (default 3). period: ms per breath 1000..10000 (default 4000).
 */
export function setup(w: int, h: int, tonev: int, pitchv: int, dotv: int, period: int) {
  tone = clamp(tonev, 0, 2);
  pitch = clamp(pitchv, 8, 24);
  dot = clamp(dotv, 2, pitch - 2);
  per = clamp(period, 1000, 10000);
  cols = max(1, w / pitch);
  rows = max(1, h / pitch);
  ox = (w - cols * pitch + pitch - dot) / 2;
  oy = (h - rows * pitch + pitch - dot) / 2;
}

/** Advances the breath by dt (ms). */
export function step(dt: time) {
  tm = (tm + clamp(int(dt), 0, 100)) % per;
  ph = tm * 40 / per;
}

/** Draws every lit dot; the wave runs along columns and rows. */
export function paint() {
  let r = 0;
  while (r < rows) {
    let c = 0;
    while (c < cols) {
      let q = (ph + c * 2 + r * 3) % 40;
      let l = q < 20 ? q / 4 : (39 - q) / 4;
      if (l > 0) { fill(ox + c * pitch, oy + r * pitch, dot, dot, br_col(tone, l)); }
      c++;
    }
    r++;
  }
}
