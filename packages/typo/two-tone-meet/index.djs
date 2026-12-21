// typo/two-tone-meet 0.1.0: two coloured copies, top part / bottom part through live clip windows; they meet, then the
// colour seam glides down and up the letters. Contract: twotonemeet_top(e), twotonemeet_bottom(e), setup, step.

let ea: el[1];
let eb: el[1];
let y0: int[2];
let n = 0;
let hh = 1;
let t = 0;
let per = 6400;
let sm = 50;

/** The top copy (its colour is the upper part). */
export function twotonemeet_top(e: el) {
  ea[0] = e;
  y0[0] = e.y;
  hh = e.h;
  n |= 1;
}

/** The bottom copy (its colour is the lower part). */
export function twotonemeet_bottom(e: el) {
  eb[0] = e;
  y0[1] = e.y;
  n |= 2;
}

function smooth(u: int): int {        // 0..1000 smoothstep
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  if (n != 3) { return; }
  let tin = 650;
  let tout = 550;
  let c0 = hh * sm / 100;
  let c = c0;
  let off = 0;
  if (t < tin) { off = muldiv(hh, 1000 - smooth(muldiv(t, 1000, tin)), 1000); }
  else if (t > per - tout) { off = muldiv(hh, smooth(muldiv(t - per + tout, 1000, tout)), 1000); }
  else {
    let u = muldiv(t - tin, 4000, per - tin - tout);   // 0..4000 over the hold: down, up, back to the middle, rest
    if (u < 1000) { c = c0 + muldiv(hh - c0, smooth(u), 1000); }
    else if (u < 2000) { c = hh - muldiv(hh, smooth(u - 1000), 1000); }
    else if (u < 3000) { c = muldiv(c0, smooth(u - 2000), 1000); }
  }
  ea[0].y = y0[0] - off;
  ea[0].clip_h = c + off;              // the window follows the part that is still above the seam
  eb[0].y = y0[1] + off;
  eb[0].clip_y = c - off;
}

/** period: ms of one cycle; seam: where the colours meet when the halves lock, % of the box height. */
export function twotonemeet_setup(period: time, seam: int) {
  per = clamp(int(period), 3000, 16000);
  sm = clamp(seam, 20, 80);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function twotonemeet_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
