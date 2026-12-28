// typo/bounce-in 0.1.0: letters drop in from above and bounce once on landing.
// Letters are separate text elements (the scene writes one <text> per character); the module remembers their rest
// position, plays: in (staggered) -> hold -> short fade-out -> pause, and loops. Up to 24 letters.
// Contract: bouncein_add(e) per letter in reading order, bouncein_setup(...) once from init(), bouncein_step(dt) from update().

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
let dist = 12;
// bounce ease out on 0..256: a fall, then hops of 1/4 and 1/16 of the height
function bounce(q: int): int {
  if (q < 160) { return q * q / 100; }
  if (q < 224) { let u = q - 192; return 256 - (1024 - u * u) / 16; }
  let u = q - 240;
  return 256 - (256 - u * u) / 16;
}
// ease out (cubic) on 0..256
function eout(q: int): int {
  let r = 256 - q;
  let r2 = r * r >> 8;
  return 256 - r2 * r / 256;
}

export function bouncein_add(e: el) {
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
    es[i].y = by[i] + (bounce(q) - 256) * dist / 256;
    es[i].alpha = clamp(q * o / 256, 0, 255);
    i++;
  }
}

/**
 * Sets the timing and d = px dropped from (2..40, default 12).
 * stagger: ms between two letters 0..1000; ms: one letter's entrance 50..5000; holdms: ms shown 0..60000.
 */
export function bouncein_setup(stagger: time, ms: time, holdms: time, d: int) {
  stag = clamp(int(stagger), 0, 1000);
  dur = clamp(int(ms), 50, 5000);
  hold = clamp(int(holdms), 0, 60000);
  dist = clamp(d, 2, 40);
  t = 0;
  ph = 0;
  paint();
}

/** Advances by dt (ms) and moves the letters. Call from update(). */
export function bouncein_step(dt: time) {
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
