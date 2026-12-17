// typo/hop-color 0.1.0: one letter at a time takes the accent colour while the previous one fades back.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: hopcolor_add(e) per letter in reading order, hopcolor_setup(...) once from init(), hopcolor_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let ca: color = #ffffff;
let cb: color = #ff4080;
let stepms = 150;
let last = -1;

export function hopcolor_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * base: letter colour; hi: accent colour; stepv: ms per letter 40..2000 (default 150). Paused 2 letters after the last one.
 */
export function hopcolor_setup(base: color, hi: color, stepv: time) {
  ca = base;
  cb = hi;
  stepms = clamp(int(stepv), 40, 2000);
  t = 0;
  last = -1;
}

/** Advances by dt (ms). Call from update(). */
export function hopcolor_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t = (t + d) % (stepms * (n + 3));
  let pos = t / stepms;
  if (pos == last) { return; }
  last = pos;
  let i = 0;
  while (i < n) {
    if (i == pos) { es[i].color = cb; }
    else if (i == pos - 1) { es[i].color = mix(ca, cb, 0.4); }
    else { es[i].color = ca; }
    i++;
  }
}
