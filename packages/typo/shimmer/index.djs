// typo/shimmer 0.1.0: a light band sweeping across the letters (colour), then a rest.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: shimmer_add(e) per letter in reading order, shimmer_setup(...) once from init(), shimmer_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let cb: color = #ffd040;
let ch: color = #ffffff;
let per = 1400;
let wd = 3;              // band half width, letters
let clean = false;
function paint() {
  let pos = 0 - 100000;                              // 1/256 letter; far away = rest
  if (t < per) { pos = muldiv((n + 2 * wd) * 256, t, per) - wd * 256; }
  let i = 0;
  while (i < n) {
    let f = max(0, 256 - abs(i * 256 - pos) / wd);
    es[i].color = mix(cb, ch, fix(f) / 256);
    i++;
  }
}

export function shimmer_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * base: letter colour; hi: colour at the centre of the band; period: ms for one sweep 300..10000 (default 1400), then it rests half as long; width: band half width in letters 1..8 (default 3).
 */
export function shimmer_setup(base: color, hi: color, period: time, width: int) {
  cb = base;
  ch = hi;
  per = clamp(int(period), 300, 10000);
  wd = clamp(width, 1, 8);
  t = 0;
  clean = false;
  paint();
}

/** Advances by dt (ms). Call from update(). */
export function shimmer_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  if (t >= per + per / 2) { t = 0; clean = false; }
  if (t >= per && clean) { return; }
  paint();
  clean = t >= per;
}
