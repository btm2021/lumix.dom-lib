// typo/fill-water 0.1.0: columns of the letters bob on a travelling swell (warp cols), a water fill drifts inside.
// Contract: fillwater_add(e) (<= 16; text has fill= and warp="cols sine L A"), fillwater_setup(period, swell, drift), fillwater_step(dt).

let es: el[16];
let n = 0;
let t = 0;
let per = 3200;
let sw = 2;
let dr = 9;
let px = 0;

export function fillwater_add(e: el) {
  if (n >= 16) { return; }
  es[n] = e;
  n++;
}

function paint() {
  let ph = muldiv(t, 256, per);
  let amp = sw;
  if (sw > 1) { amp = sw - 1 + int(sin(fix(muldiv(t, 360, per * 3))) * 2 + 1) / 2; }
  let fx = px / 1000;
  let i = 0;
  while (i < n) {
    es[i].warp_phase = ph;
    es[i].warp_amp = amp;
    es[i].fill_x = fx;
    es[i].fill_y = fx / 3;
    i++;
  }
}

/** period: ms of one swell; swell: px the columns bob; drift: px per second the water drifts. */
export function fillwater_setup(period: time, swell: int, drift: int) {
  per = clamp(int(period), 1000, 12000);
  sw = clamp(swell, 0, 6);
  dr = clamp(drift, 0, 60);
  t = 0;
  px = 0;
  paint();
}

/** Advances by dt. Call from update(). */
export function fillwater_step(dt: time) {
  let d = clamp(int(dt), 0, 100);
  t = (t + d) % (per * 3);
  px = (px + dr * d) % 36864000;        // 36864 px: a multiple of every usual tile size (32..1024, 96, 192, 384)
  paint();
}
