// fx/drum-spin 0.1.0: Dots on a ring that spin up with ease-in, hold, then brake to a stop, each trailing two fading dots.
// Dots are separate rect elements the scene places (3 per dot: head, near tail, far tail, in that order); the module only
// moves them (x, y) on a circle. One turn takes 1200 ms at full speed. The whole timeline repeats every 30000 ms.
// Contract: drumspin_add(e) per element, drumspin_setup(...) once from init(), drumspin_step(dt) from update().

const MAXE = 48;
const FULL = 300;          // full speed, thousandths of a degree per ms (one turn = 1200 ms)

let es: el[48];
let n = 0;
let t = 0;                 // ms in the 30000 ms cycle
let cx = 96;
let cy = 32;
let rad = 20;
let hf = 1;
let t0 = 5000;
let ta = 4000;
let th = 12000;
let td = 1000;
let a1 = 400000;           // angle gained during the spin-up (thousandths of a degree)
let a3 = 100000;           // angle gained while braking

/** Orbit angle (thousandths of a degree, may exceed 360000) reached at time q ms of the cycle. */
function angle_at(q: int): int {
  let u = q - t0;
  if (u <= 0) { return 0; }
  if (u < ta) {
    let k = muldiv(u, 1000, ta);
    let c = k * k / 1000 * k / 1000;
    return muldiv(a1, c, 1000);
  }
  u -= ta;
  if (u < th) { return a1 + FULL * u; }
  u -= th;
  if (u < td) {
    let k = 1000 - muldiv(u, 1000, td);
    let c = k * k / 1000 * k / 1000;
    return a1 + FULL * th + muldiv(a3, 1000 - c, 1000);
  }
  return a1 + FULL * th + a3;
}

function paint() {
  let dots = n / 3;
  let k = 0;
  while (k < dots) {
    let off = k * 360 / max(1, dots);
    let j = 0;
    while (j < 3) {
      let deg = (angle_at(t - j * 55) / 1000 + off) % 360;
      let e = es[k * 3 + j];
      e.x = cx - hf + int(cos(fix(deg)) * rad);
      e.y = cy - hf + int(sin(fix(deg)) * rad);
      j++;
    }
    k++;
  }
}

/** Registers one element: the dots in order, each as head, near tail, far tail. */
export function drumspin_add(e: el) {
  if (n >= MAXE) { return; }
  es[n] = e;
  n++;
}

/**
 * cxv, cyv: centre of the orbit; r: radius 4..80; half: half the dot size (the element's rect is placed by its top left);
 * startms: when the spin begins; accelms: ease-in length; holdms: full speed; decelms: braking length until it stops.
 */
export function drumspin_setup(cxv: int, cyv: int, r: int, half: int, startms: time, accelms: time, holdms: time, decelms: time) {
  cx = cxv;
  cy = cyv;
  rad = clamp(r, 4, 80);
  hf = clamp(half, 0, 8);
  t0 = clamp(int(startms), 0, 29000);
  ta = clamp(int(accelms), 200, 20000);
  th = clamp(int(holdms), 0, 28000);
  td = clamp(int(decelms), 200, 10000);
  a1 = FULL * ta / 3;
  a3 = FULL * td / 3;
  t = 0;
  paint();
}

/** Advances by dt (ms) and moves the dots. Call from update(). */
export function drumspin_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % 30000;
  paint();
}
