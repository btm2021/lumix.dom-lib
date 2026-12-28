// typo/stair-run 0.1.0: A stepped baseline builds one tread at a time and unwinds in reverse order.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 6400;
let distance: int = 12;

export function stairrun_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = min(t, period - t) * 256 / period;
  let high = min(n, q * n / 94);
  let span = max(1, n - 1);
  let i = 0;
  while (i < n) {
    let stepNo = min(i, high);
    letters[i].y = by[i] - stepNo * distance / span;
    letters[i].color = stepNo == i ? #ffcb50 : #aae6ff;
    i++;
  }
}

export function stairrun_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 4, 16);
  t = 0;

  paint();
}

export function stairrun_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
