// typo/echo-pairs 0.1.0: Two rings open from the central pair of letters; a smaller second jump follows each crest.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #68dcca;
let accent: color = #fff1b4;
let period: int = 4750;
let distance: int = 9;

export function echopairs_add(e: el) {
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
    let k = q - abs(i * 2 + 1 - n) * 550 / n;
    let peak = max(0, 128 - abs(k - 128));
    let echo = max(0, 88 - abs(k - 345));
    let lift = peak * (256 - peak) + echo * (176 - echo);
    letters[i].y = by[i] - distance * lift / 16384;
    letters[i].color = mix(base, accent, fix(lift) / 16384);
    i++;
  }
}

export function echopairs_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function echopairs_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
