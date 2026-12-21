// typo/fill-drift 0.1.0: the fill picture of the letters (fill= of the text) drifts along a closed Lissajous path.
// Contract: filldrift_add(e) per text element (<= 32), filldrift_setup(period, ax, ay) in init(), filldrift_step(dt).

let es: el[32];
let n = 0;
let t = 0;
let per = 9000;
let ax = 24;
let ay = 10;

export function filldrift_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let a = muldiv(t, 360, per);
  let fx = int(sin(fix(a)) * ax);
  let fy = int(sin(fix((2 * a + 90) % 360)) * ay);
  let i = 0;
  while (i < n) {
    es[i].fill_x = fx;
    es[i].fill_y = fy;
    i++;
  }
}

/** period: ms of one loop of the path; ax, ay: px the picture travels each way, across and up/down. */
export function filldrift_setup(period: time, amp_x: int, amp_y: int) {
  per = clamp(int(period), 2000, 60000);
  ax = clamp(amp_x, 0, 200);
  ay = clamp(amp_y, 0, 200);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function filldrift_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
