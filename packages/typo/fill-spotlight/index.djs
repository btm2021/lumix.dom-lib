// typo/fill-spotlight 0.1.0: the filled copy of a word shows only under a moving beam (live clip), its picture drifting
// against the beam; the beam ends by opening over the whole word. Contract: fillspotlight_add(filled), setup, step.

let es: el[4];
let n = 0;
let ww = 1;
let t = 0;
let per = 6000;
let bw = 36;

export function fillspotlight_add(e: el) {
  if (n >= 4) { return; }
  es[n] = e;
  ww = e.w;
  n++;
}

function smooth(u: int): int {
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  let sweep = per * 50 / 100;
  let open = 500;
  let hold = per * 25 / 100;
  let a = 0;
  let b = 0;
  let lo = ww * 12 / 100;
  let hi = ww - lo;
  let mid = ww / 2;
  if (t < sweep) {
    let u = muldiv(t, 2000, sweep);     // there and back to the middle
    let c = 0;
    if (u < 1000) { c = lo + muldiv(hi - lo, smooth(u), 1000); } else { c = hi - muldiv(hi - mid, smooth(u - 1000), 1000); }
    a = c - bw / 2;
    b = c + bw / 2;
  } else if (t < sweep + open) {
    let g = smooth(muldiv(t - sweep, 1000, open));
    a = mid - bw / 2 - muldiv(mid - bw / 2, g, 1000);
    b = mid + bw / 2 + muldiv(ww - mid - bw / 2, g, 1000);
  } else if (t < sweep + open + hold) {
    a = 0;
    b = ww;
  } else {
    let g = smooth(muldiv(t - sweep - open - hold, 1000, per - sweep - open - hold));
    a = muldiv(lo - bw / 2, g, 1000);
    b = ww - muldiv(ww - lo - bw / 2, g, 1000);
  }
  let i = 0;
  while (i < n) {
    es[i].clip_x = a;
    es[i].clip_w = max(0, b - a);
    es[i].fill_x = 0 - a / 3;
    i++;
  }
}

/** period: ms of one cycle; beam: px width of the beam. */
export function fillspotlight_setup(period: time, beam: int) {
  per = clamp(int(period), 3000, 20000);
  bw = clamp(beam, 8, 120);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillspotlight_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
