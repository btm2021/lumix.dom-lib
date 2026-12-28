// typo/jelly-wobble 0.1.0: the word drops, lands, its rows wobble (warp rows sine) with a decaying oscillation; hop out.
// Contract: jellywobble_add(e) (<= 8; text has warp="rows sine L 0"), jellywobble_setup(period, wobble), jellywobble_step(dt).

let es: el[8];
let by: int[8];
let n = 0;
let hh = 1;
let t = 0;
let per = 5000;
let wb = 5;

export function jellywobble_add(e: el) {
  if (n >= 8) { return; }
  es[n] = e;
  by[n] = e.y;
  hh = max(hh, e.h);
  n++;
}

function paint() {
  let fall = 380;
  let dy = 0;
  let amp = 0;
  let ph = 0;
  if (t < fall) {
    let u = muldiv(t, 1000, fall);
    dy = 0 - hh + muldiv(hh, muldiv(u, u, 1000), 1000);    // falls in, accelerating
  } else {
    let k = t - fall;
    let env = 1000 - min(1000, muldiv(k, 1000, 1600));      // dies away in 1.6 s
    env = muldiv(env, env, 1000);
    amp = muldiv(wb, env, 1000);
    ph = muldiv(k, 256, 180);                               // ~5.5 shakes per second
    if (k < 120) { dy = muldiv(2, 120 - k, 120); }          // squash on landing
    let out = per - 500;
    if (t >= out) {
      let u = muldiv(t - out, 1000, 500);
      if (u < 300) { dy = muldiv(3, u, 300); amp = 2; ph = muldiv(u, 256, 300); }
      else { let v = muldiv(u - 300, 1000, 700); dy = 3 - muldiv(hh + 3, muldiv(v, v, 1000), 1000); }
    }
  }
  let i = 0;
  while (i < n) {
    es[i].y = by[i] + dy;
    es[i].warp_amp = amp;
    es[i].warp_phase = ph % 256;
    i++;
  }
}

/** period: ms of one cycle; wobble: px of the first shake after landing. */
export function jellywobble_setup(period: time, wobble: int) {
  per = clamp(int(period), 2500, 16000);
  wb = clamp(wobble, 1, 16);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function jellywobble_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
