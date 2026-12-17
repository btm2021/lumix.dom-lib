// typo/underline 0.1.0: an underline drawing left to right, holding, then wiping out left to right.
// The line is a row of thin segments (plain divs with a background, side by side) that the scene places under the
// text: the card can drive position, alpha and colour of a layer but not its width, so the head of the line is a
// soft alpha edge moving over the segments. Up to 24 segments.
// Contract: underline_add(e) per segment left to right, underline_setup(ms, holdms) once from init(),
// underline_step(dt) from update().

const MAXL = 24;

let es: el[24];
let n = 0;
let t = 0;
let dur = 600;
let hold = 2000;

// ease out (cubic) on 0..256
function eout(q: int): int {
  let r = 256 - q;
  let r2 = r * r >> 8;
  return 256 - r2 * r / 256;
}

/** Adds the next segment (left to right). Up to 24. */
export function underline_add(e: el) {
  if (n >= MAXL) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let draw = t < dur;
  let wipe = t >= dur + hold;
  let q = 256;
  if (draw) { q = t * 256 / dur; }
  if (wipe) { q = clamp((t - dur - hold) * 256 / dur, 0, 256); }
  let head = eout(q) * n;                          // 1/256 segment
  let i = 0;
  while (i < n) {
    let a = clamp(head - i * 256, 0, 256);
    if (wipe) { a = 256 - a; }
    es[i].alpha = clamp(a, 0, 255);
    i++;
  }
}

/**
 * ms: ms to draw, and again to wipe out 100..5000 (default 600); holdms: ms the full line stays 0..60000 (default 2000).
 */
export function underline_setup(ms: time, holdms: time) {
  dur = clamp(int(ms), 100, 5000);
  hold = clamp(int(holdms), 0, 60000);
  t = 0;
  paint();
}

/** Advances by dt (ms) and sets the segments. Call from update(). */
export function underline_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= 2 * dur + hold + 300) { t = 0; }
  if (t >= dur && t < dur + hold) { return; }
  paint();
}
