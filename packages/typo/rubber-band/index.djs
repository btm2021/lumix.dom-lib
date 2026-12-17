// typo/rubber-band 0.1.0: An elastic pull anchored at the first glyph releases into a damped horizontal oscillation.

let letters: el[24];
let bx: int[24];
let n = 0;
let t = 0;
let period: int = 4600;
let distance: int = 20;

export function rubberband_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let k = muldiv(t, 1000, period);
  let pull = k < 250 ? distance * k * k / 62500 : 0;
  if (k >= 250 && k < 750) {
    let fade = 750 - k;
    pull = int(cos(fix((k - 250) * 900 / 500)) * distance) * fade * fade / 250000;
  }
  let i = 0;
  while (i < n) {
    letters[i].x = bx[i] + pull * i / max(1, n - 1);
    i++;
  }
}

export function rubberband_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 3600, 16000);
  distance = clamp(distanceIn, 4, 32);
  t = 0;

  paint();
}

export function rubberband_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
