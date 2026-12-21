// typo/needle-reveal 0.1.0: text appears in steps behind a needle: the clip window grows by w/count at every
// interval (jump, not smooth) from the left edge, then stays. Several lines can be added, each with its own start.
// Contract: needlereveal_add(e, w, count, start, interval) per line from init(), needlereveal_setup(period) once,
// needlereveal_step(dt) from update(). Runs on its own clock that loops every period ms (must divide 30000).

const MAXE = 8;

let es: el[8];
let ew: int[8];        // box width in px (full reveal)
let ec: int[8];        // steps
let es0: int[8];       // start (ms in the period)
let ei: int[8];        // ms per step
let eshown: int[8];    // last step written, -1 when nothing written yet
let n = 0;
let per = 30000;
let t = 0;

function apply(i: int) {
  let d = t - es0[i];
  let k = 0;
  if (d >= 0) { k = clamp(d / ei[i] + 1, 0, ec[i]); }
  if (k != eshown[i]) {
    eshown[i] = k;
    es[i].clip_x = 0;
    es[i].clip_w = ew[i] * k / ec[i];
  }
}

/** One line: w = box width px, count = steps (1..40), start = ms in the period when the first step lands, interval = ms per step. */
export function needlereveal_add(e: el, w: int, count: int, start: int, interval: int) {
  if (n >= MAXE) { return; }
  es[n] = e;
  ew[n] = max(1, w);
  ec[n] = clamp(count, 1, 40);
  es0[n] = max(0, start);
  ei[n] = clamp(interval, 20, 2000);
  eshown[n] = -1;
  n++;
}

/** Loop length in ms (1000..30000; use a divisor of 30000). Call after all needlereveal_add. */
export function needlereveal_setup(period: time) {
  per = clamp(int(period), 1000, 30000);
  t = 0;
  let i = 0;
  while (i < n) { apply(i); i++; }
}

/** Advance by dt ms and move the clip windows. Call from update(). */
export function needlereveal_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % per;
  let i = 0;
  while (i < n) { apply(i); i++; }
}
