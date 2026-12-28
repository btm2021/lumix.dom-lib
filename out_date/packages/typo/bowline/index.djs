// typo/bowline 0.1.0: A parabolic baseline arches in and out while its two end letters stay pinned.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 5300;
let distance: int = 8;

export function bowline_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let span = max(1, n - 1);
  let peak = int(sin(fix(t * 360 / period)) * distance);
  let i = 0;
  while (i < n) {
    let bend = 4 * i * (span - i);
    letters[i].y = by[i] - peak * bend / (span * span);
    i++;
  }
}

export function bowline_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function bowline_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
