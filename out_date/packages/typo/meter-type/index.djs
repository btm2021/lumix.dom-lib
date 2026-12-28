// typo/meter-type 0.1.0: A pair of slow harmonics drives a peak marker below each letter and tints its face by the level.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #50afa6;
let accent: color = #ffdf73;
let period: int = 6100;
let distance: int = 7;

export function metertype_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let phase = t * 360 / period;
  let i = 0;
  while (i < n) {
    let channel = i / 2;
    let a = (phase * 2 + channel * 93) % 360;
    let b = (phase * 3 + channel * 57) % 360;
    let power = 128 + int(sin(fix(a)) * 81 + sin(fix(b)) * 46);
    if (i % 2 == 0) {
      letters[i].color = mix(base, accent, fix(power) / 255);
    } else {
      letters[i].y = by[i] - power * distance / 255;
      letters[i].alpha = 105 + power / 2;
    }
    i++;
  }
}

export function metertype_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 9);
  t = 0;

  paint();
}

export function metertype_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
