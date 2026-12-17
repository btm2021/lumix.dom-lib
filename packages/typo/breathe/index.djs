// typo/breathe 0.1.0: smooth breathing brightness (alpha), optional phase lag per letter.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: breathe_add(e) per letter in reading order, breathe_setup(...) once from init(), breathe_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let lo = 90;
let rate: fix = 0.18;    // degrees per ms
let lag: fix = 0.0;      // degrees between two letters
let ph: fix = 0.0;

export function breathe_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * lov: dimmest alpha 0..250 (default 90); period: ms for one breath 400..20000 (default 2000); lagv: degrees of phase between two letters 0..90 (default 0 = all together).
 */
export function breathe_setup(lov: int, period: time, lagv: int) {
  lo = clamp(lov, 0, 250);
  rate = fix(360) / clamp(int(period), 400, 20000);
  lag = fix(clamp(lagv, 0, 90));
}

/** Advances by dt (ms). Call from update(). */
export function breathe_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  ph += rate * d;
  if (ph >= 360.0) { ph -= 360.0; }
  let i = 0;
  while (i < n) {
    es[i].alpha = lo + int((1.0 + sin(ph - lag * i)) * (255 - lo) / 2);
    i++;
  }
}
