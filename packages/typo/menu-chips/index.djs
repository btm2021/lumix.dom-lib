// typo/menu-chips 0.1.0: A reverse-video plate hands the active menu selection from one label to the next.

let letters: el[24];
let n = 0;
let t = 0;
let period: int = 3000;

export function menuchips_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let active = t / period;
  let shade = min(255, min(t % period, period - t % period) * 1700 / period);
  let i = 0;
  while (i < n) {
    let k = i / 2 == active ? shade : 0;
    if (i % 2 == 0) {
      letters[i].alpha = 18 + k * 225 / 255;
    } else {
      letters[i].color = k > 115 ? #081524 : #fff3c9;
    }
    i++;
  }
}

export function menuchips_setup(periodIn: time) {
  period = clamp(int(periodIn), 1800, 8000);
  t = 0;

  paint();
}

export function menuchips_step(dt: time) {
  if (n < 2) { return; }
  t = (t + clamp(int(dt), 0, 100)) % (period * clamp(n / 2, 1, 12));
  paint();
}
