// typo/typing 0.1.0: typewriter, letters appear one by one (visible), hold, clear, loop.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: typing_add(e) per letter in reading order, typing_setup(...) once from init(), typing_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let stag = 90;
let hold = 3000;
let shown = -1;
function show(k: int) {
  let i = 0;
  while (i < n) { es[i].visible = i < k; i++; }
  shown = k;
}

export function typing_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * stagger: ms between two letters 20..1000 (default 90); holdms: ms the whole text stays 0..60000 (default 3000).
 */
export function typing_setup(stagger: time, holdms: time) {
  stag = clamp(int(stagger), 20, 1000);
  hold = clamp(int(holdms), 0, 60000);
  t = 0;
  show(0);
}

/** Advances by dt (ms). Call from update(). */
export function typing_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  let tot = n * stag;
  if (t >= tot + hold + 500) { t = 0; }
  let k = 0;
  if (t < tot + hold) { k = min(n, t / stag); }
  if (k != shown) { show(k); }
}

/** Letters shown now (0..n): the caret goes after the last one. */
export function typing_count(): int { return shown; }
