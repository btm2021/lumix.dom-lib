// typo/sway 0.1.0: letters sway left and right in a travelling sine wave (x).
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: sway_add(e) per letter in reading order, sway_setup(...) once from init(), sway_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let amp = 2;
let rate: fix = 0.2;     // degrees per ms
let lag: fix = 45.0;     // degrees between two letters
let ph: fix = 0.0;

export function sway_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * a: amplitude in px 1..6 (default 2); period: ms for one swing 400..10000 (default 1800); lagv: degrees of phase between two letters 0..180 (default 45).
 */
export function sway_setup(a: int, period: time, lagv: int) {
  amp = clamp(a, 1, 6);
  rate = fix(360) / clamp(int(period), 400, 10000);
  lag = fix(clamp(lagv, 0, 180));
}

/** Advances by dt (ms). Call from update(). */
export function sway_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  ph += rate * d;
  if (ph >= 360.0) { ph -= 360.0; }
  let i = 0;
  while (i < n) {
    es[i].x = bx[i] + int(sin(ph - lag * i) * amp);
    i++;
  }
}
