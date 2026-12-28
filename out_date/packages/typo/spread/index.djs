// typo/spread 0.1.0: the whole line opens up from its centre, fading in.
// Letters are separate text elements (the scene writes one <text> per character); the module remembers their rest
// position, plays: in (staggered) -> hold -> short fade-out -> pause, and loops. Up to 24 letters.
// Contract: spread_add(e) per letter in reading order, spread_setup(...) once from init(), spread_step(dt) from update().

const MAXL = 24;

let es: el[24];
let bx: int[24];         // rest x
let by: int[24];         // rest y
let n = 0;
let t = 0;               // ms in the cycle
let ph = 0;              // 0 in, 1 hold, 2 out
let stag = 100;
let dur = 500;
let hold = 3000;


// ease out (cubic) on 0..256
function eout(q: int): int {
  let r = 256 - q;
  let r2 = r * r >> 8;
  return 256 - r2 * r / 256;
}

export function spread_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  let end = (n - 1) * stag + dur + hold;           // start of the fade-out
  let o = 256;
  if (t > end) { o = max(0, 256 - (t - end) * 256 / 400); }
  let i = 0;
  while (i < n) {
    let q = clamp((t - i * stag) * 256 / dur, 0, 256);
    let cx = (bx[0] + bx[n - 1]) / 2;
    es[i].x = cx + (bx[i] - cx) * eout(q) / 256;
    es[i].alpha = clamp(q * o / 256, 0, 255);
    i++;
  }
}

/**
 * Sets the timing.
 * stagger: ms between two letters 0..1000 (ignored here: all letters move together); ms: one letter's entrance 50..5000; holdms: ms shown 0..60000.
 */
export function spread_setup(stagger: time, ms: time, holdms: time) {
  stag = 0;
  dur = clamp(int(ms), 50, 5000);
  hold = clamp(int(holdms), 0, 60000);

  t = 0;
  ph = 0;
  paint();
}

/** Advances by dt (ms) and moves the letters. Call from update(). */
export function spread_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  let ie = (n - 1) * stag + dur;
  let end = ie + hold;
  if (t >= end + 700) { t = 0; ph = 0; }
  if (ph == 0) {
    paint();
    if (t >= ie) { ph = 1; }
  } else if (ph == 1) {
    if (t > end) { ph = 2; }
  } else {
    paint();
  }
}
