// typo/fill-pour 0.1.0: a liquid (fill= of the letters) rises in the word letter by letter with a sloshing surface (live
// clip_y), holds, drains. Contract: fillpour_add(e) per letter of the filled copy (<= 32), fillpour_setup(...), fillpour_step(dt).

let es: el[32];
let hh: int[32];
let n = 0;
let t = 0;
let per = 7000;
let sl = 2;
let fl = 10;

export function fillpour_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  hh[n] = e.h;
  n++;
}

function smooth(u: int): int {
  let v = clamp(u, 0, 1000);
  return muldiv(muldiv(v, v, 1000), 3000 - 2 * v, 1000);
}

function paint() {
  let tfill = per * 40 / 100;
  let drain = per * 18 / 100;
  let hold = per - tfill - drain - 300;
  let lvl = 1000;                       // 0 empty .. 1000 full
  let calm = 0;                         // 0 waves .. 1000 still
  if (t < tfill) { lvl = smooth(muldiv(t, 1000, tfill)); }
  else if (t < tfill + hold) { calm = min(1000, muldiv(t - tfill, 1000, 900)); }
  else if (t < tfill + hold + drain) { lvl = 1000 - smooth(muldiv(t - tfill - hold, 1000, drain)); calm = 600; }
  else { lvl = 0; }
  let fx = 0 - muldiv(t, fl, 1000);
  let i = 0;
  while (i < n) {
    let h = hh[i];
    let w = int(sin(fix((i * 50 + t * 36 / 100) % 360)) * sl);
    w = muldiv(w, 1000 - calm, 1000);
    let top = h - muldiv(h + 2 * sl, lvl, 1000) + sl + w;
    es[i].clip_y = clamp(top, 0, h);
    es[i].fill_x = fx;
    i++;
  }
}

/** period: ms of one fill / hold / drain cycle; slosh: px of the surface wave; flow: px per second the liquid drifts. */
export function fillpour_setup(period: time, slosh: int, flow: int) {
  per = clamp(int(period), 3000, 20000);
  sl = clamp(slosh, 0, 6);
  fl = clamp(flow, 0, 60);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillpour_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
