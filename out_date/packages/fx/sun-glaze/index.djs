// fx/sun-glaze 0.1.0: a translucent band glides over what is already drawn (a photo, a panel) by moving a plain box
// and driving its alpha: no canvas, so the picture underneath stays visible. Up to 4 bands, staggered.
// Contract: sunglaze_add(e) per band (a <div> with a background colour), sunglaze_setup(...) once from init(),
// sunglaze_step(dt) from update().

const MAXB = 4;

let es: el[4];
let n = 0;
let t = 0;
let a0 = 0;          // start position (px) of a band's left/top edge
let a1 = 100;        // end position (px)
let dur = 2400;      // ms of travel
let gap = 400;       // ms of rest (band parked at the end, outside the sign)
let alp = 90;        // band opacity 0..255
let ax = 0;          // 0 = moves along x, 1 = along y
let stag = 0;        // ms between two bands
let lin = 0;         // 0 = ease out, 1 = linear

function eout(u: int): int {
  let v = clamp(1000 - u, 0, 1000);
  return 1000 - v * v / 1000 * v / 1000;
}

function paint() {
  let cyc = dur + gap;
  let i = 0;
  while (i < n) {
    let c = (t + cyc * 4 - stag * i) % cyc;
    let u = 1000;
    if (c <= dur) {
      u = c * 1000 / dur;
      if (lin == 0) { u = eout(u); }
    }
    let p = a0 + muldiv(a1 - a0, u, 1000);
    if (ax == 0) { es[i].x = p; } else { es[i].y = p; }
    i++;
  }
}

/** Adds a band (max 4). Give it its own <div> with a background colour; its rect is the band's size. */
export function sunglaze_add(e: el) {
  if (n >= MAXB) { return; }
  es[n] = e;
  e.alpha = alp;
  n++;
}

/**
 * from, to: start and end position (px) of the band's left (or top) edge, -200..2000.
 * ms: travel 200..20000; pause: rest between sweeps 0..20000; opacity 0..255 (default 90);
 * axis 0 = x, 1 = y; stagger: ms between bands 0..5000; linear 1 = constant speed (default ease out).
 */
export function sunglaze_setup(from: int, to: int, ms: time, pause: time, opacity: int, axis: int, stagger: time, linear: int) {
  a0 = clamp(from, -200, 2000);
  a1 = clamp(to, -200, 2000);
  dur = clamp(int(ms), 200, 20000);
  gap = clamp(int(pause), 0, 20000);
  alp = clamp(opacity, 0, 255);
  ax = clamp(axis, 0, 1);
  stag = clamp(int(stagger), 0, 5000);
  lin = clamp(linear, 0, 1);
  t = 0;
  let i = 0;
  while (i < n) { es[i].alpha = alp; i++; }
  paint();
}

/** Advances by dt (ms) and moves the bands. Call from update(). */
export function sunglaze_step(dt: time) {
  let cyc = dur + gap;
  t = (t + max(int(dt), 0) % cyc) % cyc;   // modulo first: a big seek step (preview, tests) still lands on the right phase
  paint();
}
