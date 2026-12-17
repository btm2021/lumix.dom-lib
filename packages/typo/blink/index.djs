// typo/blink 0.1.0: soft blink of the whole word (alpha), 250 ms ramps.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: blink_add(e) per letter in reading order, blink_setup(...) once from init(), blink_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let on = 1500;
let off = 500;
let lo = 40;
let last = -1;

export function blink_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * onms: ms bright 200..20000 (default 1500); offms: ms dim 100..20000 (default 500); lov: dim alpha 0..200 (default 40).
 */
export function blink_setup(onms: time, offms: time, lov: int) {
  on = clamp(int(onms), 200, 20000);
  off = clamp(int(offms), 100, 20000);
  lo = clamp(lov, 0, 200);
  t = 0;
  last = -1;
}

/** Advances by dt (ms). Call from update(). */
export function blink_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  if (t >= on + off + 500) { t -= on + off + 500; }
  let a = 255;
  if (t >= on + 250) { a = lo; }
  else if (t >= on) { a = 255 - (255 - lo) * (t - on) / 250; }
  if (t >= on + 250 + off) { a = lo + (255 - lo) * (t - on - 250 - off) / 250; }
  if (a == last) { return; }
  last = a;
  let i = 0;
  while (i < n) { es[i].alpha = a; i++; }
}
