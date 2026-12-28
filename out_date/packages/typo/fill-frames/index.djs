// typo/fill-frames 0.1.0: frames stacked vertically in the fill picture of the text, stepped at fps (a GIF in the letters).
// Contract: fillframes_add(e) (<= 32), fillframes_setup(frame_h, frames, fps, pingpong), fillframes_step(dt).

let es: el[32];
let n = 0;
let fh = 32;
let nf = 8;
let ms = 100;
let pp = false;
let t = 0;
let cur = 0 - 1;

export function fillframes_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let k = t / ms;
  let span = pp && nf > 1 ? 2 * nf - 2 : nf;
  k = k % span;
  if (k >= nf) { k = span - k; }
  if (k == cur) { return; }
  cur = k;
  let i = 0;
  while (i < n) {
    es[i].fill_y = k * fh;
    i++;
  }
}

/** frame_h: px of one frame; frames: how many; fps: frames per second; pingpong: forward then back. */
export function fillframes_setup(frame_h: int, frames: int, fps: int, pingpong: bool) {
  fh = clamp(frame_h, 1, 512);
  nf = clamp(frames, 1, 64);
  ms = 1000 / clamp(fps, 1, 30);
  pp = pingpong;
  t = 0;
  cur = 0 - 1;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillframes_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= 3600000) { t = 0; }
  paint();
}
