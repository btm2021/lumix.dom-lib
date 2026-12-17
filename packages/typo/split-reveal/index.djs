// typo/split-reveal 0.1.0: Left and right halves slide together as two rigid groups, hold and reopen on a loop.

let letters: el[24];
let bx: int[24];
let n = 0;
let t = 0;
let period: int = 6000;
let distance: int = 18;

export function splitreveal_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(min(t, period - t), 1000, period);
  let k = max(0, 200 - q);
  let travel = distance * k * k / 40000;
  let i = 0;
  while (i < n) {
    let side = 2 * i + 1 - n;
    letters[i].x = bx[i] + (side < 0 ? -travel : (side > 0 ? travel : 0));
    letters[i].alpha = 255 - k;
    i++;
  }
}

export function splitreveal_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 40);
  t = 0;

  paint();
}

export function splitreveal_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
