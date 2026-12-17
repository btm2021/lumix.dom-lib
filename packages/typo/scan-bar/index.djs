// typo/scan-bar 0.1.0: a soft highlight bar sweeping across behind a text, then a rest.
// The bar is a plain div the scene places behind the text (rect = its start position and size, background =
// its colour). The module moves x linearly and drives alpha: fades in at the start, out at the end.
// Contract: scanbar_setup(e, span, ms, pausems, peak) once from init(), scanbar_step(dt) from update().

let b: el;
let bx0 = 0;
let bw = 0;
let sp = 100;
let t = 0;
let dur = 1500;
let pause = 1200;
let pk = 110;

/**
 * Takes the bar e (its current x is the start, its w the bar width). span: px of the whole run (the bar's right edge
 * ends at x + span) 20..400; ms: ms of one sweep 300..20000 (default 1500); pausems: ms of rest 0..60000 (default 1200);
 * peak: alpha of the bar in the middle 20..255 (default 110).
 */
export function scanbar_setup(e: el, span: int, ms: time, pausems: time, peak: int) {
  b = e;
  bx0 = e.x;
  bw = e.w;
  sp = clamp(span, bw + 1, 400);
  dur = clamp(int(ms), 300, 20000);
  pause = clamp(int(pausems), 0, 60000);
  pk = clamp(peak, 20, 255);
  t = 0;
  b.alpha = 0;
}

/** Advances by dt (ms) and sets the bar. Call from update(). */
export function scanbar_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= dur + pause) { t = 0; }
  if (t >= dur) { b.alpha = 0; return; }
  let q = t * 256 / dur;
  b.x = bx0 + (sp - bw) * q / 256;
  b.alpha = pk * clamp(min(q, 256 - q) * 6, 0, 256) / 256;
}
