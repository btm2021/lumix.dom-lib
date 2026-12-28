// typo/slot-digits 0.1.0: a number spinning like a slot machine, settling digit by digit from the left.
// One text element holds the whole number (the first text of the element sets its slot length: write as many
// digits as the value has). Random digits come from rand() (seeded: the same run every time).
// Contract: slot_setup(e, value, ms, holdms) once from init(), slot_step(dt) from update().

let e: el;
let v = 0;
let nd = 1;               // digits of v
let dur = 1200;
let hold = 2500;
let t = 0;
let last = -1;
let fin = false;

function pow10(k: int): int {
  let p = 1;
  let j = 0;
  while (j < k) { p = p * 10; j++; }
  return p;
}

/**
 * Takes the text element te and the value 0..999999999 it settles on. ms: ms of the whole spin 300..10000
 * (default 1200); holdms: ms the settled number stays 0..60000 (default 2500).
 */
export function slot_setup(te: el, value: int, ms: time, holdms: time) {
  e = te;
  v = clamp(value, 0, 999999999);
  nd = 1;
  while (nd < 9 && pow10(nd) <= v) { nd++; }
  dur = clamp(int(ms), 300, 10000);
  hold = clamp(int(holdms), 0, 60000);
  t = 0;
  last = -1;
  fin = false;
}

/** Advances by dt (ms); the digits change every 60 ms. Call from update(). */
export function slot_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= dur + hold) { t = 0; last = -1; fin = false; }
  if (t >= dur) {
    if (!fin) { e.text = str(v); fin = true; }
    return;
  }
  let r = t / 60;
  if (r == last) { return; }
  last = r;
  let k = t * nd / dur;                  // digits settled
  let low = pow10(nd - k);               // the unsettled part is below this
  let x = 0;
  if (k == 0) { x = pow10(nd - 1) + rand(9 * pow10(nd - 1)); }
  else { x = v / low * low + rand(low); }
  e.text = str(x);
}
