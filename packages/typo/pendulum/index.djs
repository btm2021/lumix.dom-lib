// typo/pendulum 0.1.0: A hanging word follows a constant-radius arc and pauses naturally at both turning points.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 6200;
let distance: int = 32;

export function pendulum_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let angle = sin(fix(t * 360 / period)) * 43;
  let pos = int(sin(angle) * distance);
  let lift = distance - int(cos(angle) * distance);
  let i = 0;
  while (i < n) {
    letters[i].x = bx[i] + pos;
    letters[i].y = by[i] - lift;
    i++;
  }
}

export function pendulum_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 3500, 16000);
  distance = clamp(distanceIn, 10, 45);
  t = 0;

  paint();
}

export function pendulum_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
