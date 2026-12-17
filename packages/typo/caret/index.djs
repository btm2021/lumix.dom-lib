// typo/caret 0.1.0: a blinking text caret with 80 ms ramps (no hard flash).
// The caret is a plain element the scene draws (a thin div with a background, or a "_" / "|" text).
// Contract: caret_setup(e, onms, offms) once from init(), caret_step(dt) from update(), caret_move(x) to move it.

let c: el;
let t = 0;
let on = 530;
let off = 400;
let last = -1;

/** Takes the caret element e. onms: ms bright 100..5000 (default 530); offms: ms dark 100..5000 (default 400). */
export function caret_setup(e: el, onms: time, offms: time) {
  c = e;
  on = clamp(int(onms), 100, 5000);
  off = clamp(int(offms), 100, 5000);
  t = 0;
  last = -1;
}

/** Moves the caret to x (px, left edge). */
export function caret_move(x: int) { c.x = x; }

/** Advances by dt (ms) and sets the alpha. Call from update(). */
export function caret_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  let cyc = on + off + 160;
  if (t >= cyc) { t -= cyc; }
  let a = 255;
  if (t >= on + 80 + off) { a = 255 * (t - on - 80 - off) / 80; }
  else if (t >= on + 80) { a = 0; }
  else if (t >= on) { a = 255 - 255 * (t - on) / 80; }
  if (a == last) { return; }
  last = a;
  c.alpha = a;
}
