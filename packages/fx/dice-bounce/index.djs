// fx/dice-bounce 0.1.0: a square dice hops three times across the floor, changes face on every landing,
// casts a shadow that shrinks with height and ends with a ring of sparks and a short dent of the target.
// The scene supplies 18 plain rectangles (no children, so a script may move them) and registers them in this order:
//   0 body, 1 wide shadow, 2 narrow shadow, 3..9 pips (top-left, top-right, mid-left, centre, mid-right,
//   bottom-left, bottom-right), 10..17 sparks. The scene owns size, colour and stacking order.
// Contract: dicebounce_add(e) x18, dicebounce_setup(...) once from init(), dicebounce_step(dt) from update(),
//   dicebounce_dent() reads how many px the landing target should sink right now.

const MAXE = 18;
let es: el[18];
let n = 0;
let per = 30000;
let t = 0;           // ms inside the cycle
let X0 = 192;        // left edge of the dice at the start
let X1 = 40;         // left edge of the dice when it comes to rest
let FL = 50;         // y of the floor (bottom edge of the dice)
let S = 24;          // dice side in px
let H = 20;          // height of the first hop in px
let ROLL = 1600;     // ms from the first take-off to the last landing
let ST = 0;          // ms of the cycle at which the roll starts
let DENT = 4;        // px the target sinks on the last landing
let faces: int[4] = [2, 5, 3, 6];
let masks: int[7] = [0, 8, 65, 73, 99, 107, 119];   // pip bits per face 1..6
let pxo: int[7];
let pyo: int[7];
let pp = 4;
let sdx: int[8] = [10, 7, 0, -7, -10, -7, 0, 7];
let sdy: int[8] = [0, -7, -10, -7, 0, 7, 10, 7];

function dentpx(u: int): int {
  if (u < 0 || u >= 300) { return 0; }
  if (u < 90) { return DENT * u / 90; }
  return DENT * (300 - u) / 210;
}

function paint() {
  let r = t - ST;
  let vis = r >= 0;
  let x = X0;
  let lift = 0;
  let face = faces[0];
  if (r >= ROLL) {
    x = X1;
    face = faces[3];
  } else if (r >= 0) {
    x = X0 + muldiv(X1 - X0, r, ROLL);
    let b1 = ROLL * 100 / 224;
    let b2 = ROLL * 174 / 224;
    let s = 0;
    let e = b1;
    let h = H;
    let f = faces[0];
    if (r >= b2) {
      s = b2; e = ROLL; h = H * 25 / 100; f = faces[2];
    } else if (r >= b1) {
      s = b1; e = b2; h = H * 55 / 100; f = faces[1];
    }
    let u = muldiv(r - s, 1000, max(1, e - s));
    lift = muldiv(h * 4, u * (1000 - u), 1000000);
    face = f;
  }
  let dent = dentpx(r - ROLL);
  let y = FL - S - lift + dent;
  let b = es[0];
  b.x = x; b.y = y; b.visible = vis;
  let sh = lift * 100 / max(1, H);
  let w = es[1];
  w.x = x - 1; w.y = FL + dent; w.visible = vis && sh < 30;
  let m = es[2];
  m.x = x + S / 4; m.y = FL + dent; m.visible = vis && sh < 70;
  let bits = masks[face];
  let i = 0;
  while (i < 7) {
    let p = es[3 + i];
    p.x = x + pxo[i]; p.y = y + pyo[i];
    p.visible = vis && ((bits >> i) & 1) == 1;
    i++;
  }
  let u2 = r - ROLL;
  let cx = X1 + S / 2;
  let k = 0;
  while (k < 8) {
    let q = es[10 + k];
    if (u2 >= 0 && u2 < 300) {
      let g = 2 + 10 * u2 / 300;     // ring grows from 2 to 12 px (axis directions are 10 long, scaled)
      q.x = cx + sdx[k] * g / 10 - 1;
      q.y = FL + sdy[k] * g / 10 - 1;
      q.alpha = 255 - 255 * u2 / 300;
    } else {
      q.alpha = 0;
    }
    k++;
  }
}

/** Registers the next of the 18 rectangles (order in the header comment). */
export function dicebounce_add(e: el) {
  if (n >= MAXE) { return; }
  es[n] = e;
  n++;
}

/**
 * x_from, x_to: left edge at start (may be off-panel) and at rest; floor: y of the bottom edge; size: dice side 12..40;
 * hop: height of the first hop 6..40 (the next two are 55% and 25%); roll: ms of the whole roll 600..4000;
 * start: ms into the cycle when it begins; dent: px the target sinks on the last landing 0..8.
 */
export function dicebounce_setup(x_from: int, x_to: int, floor: int, size: int, hop: int, roll: int, start: int, dent: int) {
  X0 = x_from;
  X1 = x_to;
  FL = floor;
  S = clamp(size, 12, 40);
  H = clamp(hop, 6, 40);
  ROLL = clamp(roll, 600, 4000);
  ST = max(0, start);
  DENT = clamp(dent, 0, 8);
  pp = max(2, S / 6);
  let mg = max(2, S / 8);
  let mid = (S - pp) / 2;
  let rt = S - mg - pp;
  pxo[0] = mg;  pyo[0] = mg;
  pxo[1] = rt;  pyo[1] = mg;
  pxo[2] = mg;  pyo[2] = mid;
  pxo[3] = mid; pyo[3] = mid;
  pxo[4] = rt;  pyo[4] = mid;
  pxo[5] = mg;  pyo[5] = rt;
  pxo[6] = rt;  pyo[6] = rt;
  t = 0;
  paint();
}

/** Cycle length in ms; call after setup so the loop is as long as the programs of the scene (default 30000). */
export function dicebounce_cycle(ms: int) {
  per = max(2000, ms);
}

/** Advance by dt (ms) and move the rectangles. Call from update(). */
export function dicebounce_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % per;
  paint();
}

/** Px the landing target should sink right now (0 outside the 300 ms after the last landing). Move the target with it. */
export function dicebounce_dent(): int {
  return dentpx(t - ST - ROLL);
}
