// typo/word-brackets 0.1.0: A pair of inward-facing brackets closes around one headline and lights the lock point.

let letters: el[24];
let bx: int[24];
let n = 0;
let t = 0;
let period: int = 4500;
let distance: int = 20;

export function wordbrackets_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let k = clamp(128 - int(cos(fix(t * 360 / period)) * 156), 0, 256);
  let i = 0;
  while (i < n) {
    let part = i % 3;
    if (part == 0) {
      letters[i].color = mix(#ffbb44, #fffbd4, fix(k) / 256);
    } else {
      letters[i].x = bx[i] + (part == 1 ? 1 : -1) * distance * k / 256;
      letters[i].alpha = 115 + k * 140 / 256;
    }
    i++;
  }
}

export function wordbrackets_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 3, 36);
  t = 0;

  paint();
}

export function wordbrackets_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
