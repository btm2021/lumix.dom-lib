// typo/fall-out 0.1.0: letters hold, fall away one by one (y + alpha), then fade back in, loop.
// Letters are separate text elements (the scene writes one <text> per character). Up to 24 letters; a single
// element (live data text) works too: add it as the only "letter".
// Contract: fallout_add(e) per letter in reading order, fallout_setup(...) once from init(), fallout_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let hold = 2500;
let stag = 90;
let dur = 500;
let dist = 20;
let clean = false;
function paint() {
  let fe = hold + (n - 1) * stag + dur;            // every letter has fallen
  let i = 0;
  while (i < n) {
    if (t < fe + 600) {
      let q = clamp((t - hold - i * stag) * 256 / dur, 0, 256);
      es[i].y = by[i] + q * q / 256 * dist / 256;
      es[i].alpha = 255 - min(q, 255);
    } else {
      es[i].y = by[i];
      es[i].alpha = clamp((t - fe - 600) * 255 / 300, 0, 255);
    }
    i++;
  }
}

export function fallout_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

/**
 * holdms: ms the word stays 0..60000 (default 2500); stagger: ms between two letters 0..1000 (default 90); d: px fallen 4..40 (default 20).
 */
export function fallout_setup(holdms: time, stagger: time, d: int) {
  hold = clamp(int(holdms), 0, 60000);
  stag = clamp(int(stagger), 0, 1000);
  dist = clamp(d, 4, 40);
  t = 0;
  clean = false;
  paint();
}

/** Advances by dt (ms). Call from update(). */
export function fallout_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t += d;
  let fe = hold + (n - 1) * stag + dur;
  if (t >= fe + 900) { t = 0; }
  if (t < hold) {
    if (clean) { return; }
    clean = true;
  } else { clean = false; }
  paint();
}
