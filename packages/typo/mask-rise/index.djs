// typo/mask-rise 0.1.0: letters rise out of a slot under their baseline (live clip window), hold, sink back.
// Contract: maskrise_add(e) per letter in reading order (<= 32), maskrise_setup(...) once in init(), maskrise_step(dt).
// Writes y and clip_h of each letter: the window [top of box, box bottom) stays where the letter rests.

let es: el[32];
let by: int[32];
let bh: int[32];
let n = 0;
let t = 0;
let per = 5200;
let stg = 70;
let ov = 3;

export function maskrise_add(e: el) {
  if (n >= 32) { return; }
  es[n] = e;
  by[n] = e.y;
  bh[n] = e.h;
  n++;
}

// ease out back on 0..1000 -> offset 0..1000 with an overshoot of ov px at the top
function lift(i: int, u: int): int {
  // u 0..1000 progress of the rise; returns how far below rest (px), negative = above (overshoot)
  let h = bh[i];
  if (u <= 0) { return h; }
  if (u >= 1000) { return 0; }
  let up = 700;
  if (u < up) {
    let q = 1000 - muldiv(u, 1000, up);              // 1000 -> 0
    return muldiv(h + ov, muldiv(q, q, 1000), 1000) - ov;
  }
  let r = muldiv(u - up, 1000, 1000 - up);           // 0 -> 1000 settle back from -ov to 0
  return 0 - ov + muldiv(ov, r, 1000);
}

function paint() {
  let rise = 520;
  let sink = 360;
  let hold = per - rise - sink - 2 * stg * max(0, n - 1) - 400;
  if (hold < 400) { hold = 400; }
  let i = 0;
  while (i < n) {
    let ti = t - i * stg;
    let dy = bh[i];
    if (ti >= 0 && ti < rise) { dy = lift(i, muldiv(ti, 1000, rise)); }
    else if (ti >= rise) {
      let ts = ti - rise - hold;
      if (ts < 0) { dy = 0; }
      else if (ts < sink) { dy = muldiv(bh[i], muldiv(ts, ts, sink), sink); }
      else { dy = bh[i]; }
    }
    es[i].y = by[i] + dy;
    es[i].clip_h = max(0, bh[i] - dy);
    i++;
  }
}

/** period: ms of one cycle; stagger: ms between letters; overshoot: px the letter rises above its rest before settling. */
export function maskrise_setup(period: time, stagger: time, overshoot: int) {
  per = clamp(int(period), 2500, 16000);
  stg = clamp(int(stagger), 0, 400);
  ov = clamp(overshoot, 0, 8);
  t = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function maskrise_step(dt: time) {
  t += clamp(int(dt), 0, 100);
  if (t >= per) { t -= per; }
  paint();
}
