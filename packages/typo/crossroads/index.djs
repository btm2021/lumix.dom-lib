// typo/crossroads 0.1.0: Two static destinations exchange lanes in wide opposing arcs without swapping text data.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 11300;
let distance: int = 15;

export function crossroads_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  if (n < 2) { return; }
  let half = (t * 2) / period;
  let q = clamp((t * 2 % period) * 360 / period - 180, 0, 180);
  let phase = fix(half * 180 + q);
  let k = 128 - int(cos(phase) * 128);
  let lift = int(sin(phase) * distance);
  let i = 0;
  while (i < n) {
    let target = i % 2 == 0 ? min(n - 1, i + 1) : i - 1;
    letters[i].x = bx[i] + (bx[target] - bx[i]) * k / 256;
    letters[i].y = by[i] + (i % 2 == 0 ? lift : -lift);
    i++;
  }
}

export function crossroads_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 8000, 16000);
  distance = clamp(distanceIn, 10, 17);
  t = 0;

  paint();
}

export function crossroads_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
