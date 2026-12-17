// typo/rainbow 0.1.0: moderate-brightness rainbow running across the letters (colour).
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: rainbow_add(e) per letter in reading order, rainbow_setup(...) once from init(), rainbow_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let per = 4000;
let gap = 120;           // hue offset between two letters (hue circle = 1320)
// hue h on a circle of 1320 (6 sectors of 220): red, yellow, green, cyan, blue, magenta
function hue(h: int): color {
  let k = h % 1320;
  let s = k / 220;
  let f = k % 220;
  if (s == 0) { return rgb(220, f, 0); }
  if (s == 1) { return rgb(220 - f, 220, 0); }
  if (s == 2) { return rgb(0, 220, f); }
  if (s == 3) { return rgb(0, 220 - f, 220); }
  if (s == 4) { return rgb(f, 0, 220); }
  return rgb(220, 0, 220 - f);
}

export function rainbow_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * period: ms for one turn of the colours 500..20000 (default 4000); spreadv: hue step between two letters 0..400 (default 120; 0 = all letters one colour).
 */
export function rainbow_setup(period: time, spreadv: int) {
  per = clamp(int(period), 500, 20000);
  gap = clamp(spreadv, 0, 400);
}

/** Advances by dt (ms). Call from update(). */
export function rainbow_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t = (t + d) % per;
  let base = t * 1320 / per;
  let i = 0;
  while (i < n) { es[i].color = hue(base + gap * i); i++; }
}
