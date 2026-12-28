// typo/rise-fade 0.1.0: A staggered line of letters drifts upward and fades, then returns from below.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 6100;
let distance: int = 10;

export function risefade_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1000, period);
  let i = 0;
  while (i < n) {
    let u = (q + 1000 - i * 490 / n) % 1000;
    let k = u < 160 ? u - 160 : (u > 840 ? u - 840 : 0);
    letters[i].y = by[i] - distance * k / 160;
    letters[i].alpha = 255 - abs(k) * 255 / 160;
    i++;
  }
}

export function risefade_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function risefade_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
