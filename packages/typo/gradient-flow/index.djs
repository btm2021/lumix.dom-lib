// typo/gradient-flow 0.1.0: a two-colour gradient flowing along the letters (colour).
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: gflow_add(e) per letter in reading order, gflow_setup(...) once from init(), gflow_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let ca: color = #ffd040;
let cb: color = #ff4080;
let per = 4000;
let gap = 48;            // phase step between two letters (a full cycle = 512)

export function gflow_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * c1, c2: the two colours; period: ms for one cycle 500..20000 (default 4000); spreadv: phase step between letters 0..128 (default 48).
 */
export function gflow_setup(c1: color, c2: color, period: time, spreadv: int) {
  ca = c1;
  cb = c2;
  per = clamp(int(period), 500, 20000);
  gap = clamp(spreadv, 0, 128);
}

/** Advances by dt (ms). Call from update(). */
export function gflow_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t = (t + d) % per;
  let i = 0;
  while (i < n) {
    let k = (t * 512 / per + gap * i) % 512;
    es[i].color = mix(ca, cb, fix(k < 256 ? k : 511 - k) / 256);
    i++;
  }
}
