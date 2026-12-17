// typo/ticker-swap 0.1.0: A vertical two-line exchange crossfades the outgoing and incoming headlines at the ends of their travel.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 3500;

export function tickerswap_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let current = t / period;
  let nextLine = (current + 1) % n;
  let q = clamp((t % period) * 256 / period - 176, 0, 80);
  let k = q * q * (240 - 2 * q) / 2000;
  let i = 0;
  while (i < n) {
    if (n == 1) {
      letters[i].alpha = 255;
      letters[i].y = by[i];
    } else if (i == current) {
      letters[i].alpha = 255 - min(k, 255);
      letters[i].y = by[i] - k * 23 / 256;
    } else if (i == nextLine) {
      letters[i].alpha = min(k, 255);
      letters[i].y = by[i] + (256 - k) * 23 / 256;
    } else {
      letters[i].alpha = 0;
    }
    i++;
  }
}

export function tickerswap_setup(periodIn: time) {
  period = clamp(int(periodIn), 2400, 20000);
  t = 0;

  paint();
}

export function tickerswap_step(dt: time) {
  if (n == 0) { return; }
  t = (t + clamp(int(dt), 0, 100)) % (period * n);
  paint();
}
