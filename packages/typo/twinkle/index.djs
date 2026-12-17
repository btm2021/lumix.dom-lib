// typo/twinkle 0.1.0: each letter twinkles at its own pace (alpha), deterministic.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: twinkle_add(e) per letter in reading order, twinkle_setup(...) once from init(), twinkle_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let lo = 110;
let per = 1600;

export function twinkle_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * lov: dimmest alpha 0..230 (default 110); period: ms of the slowest letter, others are 1x..2x faster 400..10000 (default 1600).
 */
export function twinkle_setup(lov: int, period: time) {
  lo = clamp(lov, 0, 230);
  per = clamp(int(period), 400, 10000);
}

/** Advances by dt (ms). Call from update(). */
export function twinkle_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t = (t + d) % (per * 4);
  let i = 0;
  while (i < n) {
    let ang = (t * 90 * (4 + i * 3 % 5) / per + i * 137) % 360;
    es[i].alpha = lo + int((1.0 + sin(fix(ang))) * (255 - lo) / 2);
    i++;
  }
}
