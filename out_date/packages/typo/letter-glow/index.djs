// typo/letter-glow 0.1.0: A traveling light blooms into two offset text copies while the original face stays perfectly still.

let letters: el[24];
let bx: int[24];
let n = 0;
let t = 0;
let period: int = 4900;

export function letterglow_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let count = n / 3;
  let center = t * (count + 4) * 128 / period - 256;
  let i = 0;
  while (i < n) {
    let k = max(0, 255 - abs(muldiv(i / 3, 128, 1) - center));
    let layer = i % 3;
    if (layer == 2) {
      letters[i].color = mix(#74dfff, #ffffff, fix(k) / 255);
    } else {
      letters[i].alpha = k * 2 / 3;
      letters[i].x = bx[i] + (layer == 0 ? -1 : 1) * (1 + k / 112);
    }
    i++;
  }
}

export function letterglow_setup(periodIn: time) {
  period = clamp(int(periodIn), 2000, 16000);
  t = 0;

  paint();
}

export function letterglow_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
