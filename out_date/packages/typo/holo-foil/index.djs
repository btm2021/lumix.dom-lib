// typo/holo-foil 0.1.0: the word tilts slightly (warp rows ramp) and an iridescent fill slides with the tilt.
// Contract: holofoil_add(e) (<= 16; text has fill= and warp="rows ramp L 0"), holofoil_setup(period, tilt, sweep), holofoil_step(dt).

let es: el[16];
let n = 0;
let t = 0;
let per = 4000;
let tl = 2;
let sw = 40;

export function holofoil_add(e: el) {
  if (n >= 16) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let s = sin(fix(muldiv(t, 360, per)));
  let a = int(s * tl * 2);       // warp amp: ramp table +-127 over L rows; 2 x tilt keeps the letters' own height in range
  let f = int(s * sw);
  let i = 0;
  while (i < n) {
    es[i].warp_amp = a;
    es[i].fill_x = f;
    es[i].fill_y = f / 2;
    i++;
  }
}

/** period: ms of one tilt there and back; tilt: px of lean at the top and bottom rows; sweep: px the rainbow slides. */
export function holofoil_setup(period: time, tilt: int, sweep: int) {
  per = clamp(int(period), 1500, 16000);
  tl = clamp(tilt, 0, 8);
  sw = clamp(sweep, 4, 200);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function holofoil_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
