// typo/seesaw 0.1.0: A straight baseline rocks about its midpoint and shifts warmth to the higher end.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #5f9bff;
let accent: color = #ffd455;
let period: int = 5900;
let distance: int = 8;

export function seesaw_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let swing = int(sin(fix(t * 360 / period)) * 255);
  let span = max(1, n - 1);
  let i = 0;
  while (i < n) {
    let offset = swing * (2 * i + 1 - n) / span;
    letters[i].y = by[i] + distance * offset / 255;
    letters[i].color = mix(base, accent, fix(255 - offset) / 510);
    i++;
  }
}

export function seesaw_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function seesaw_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
