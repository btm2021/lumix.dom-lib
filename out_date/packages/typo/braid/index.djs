// typo/braid 0.1.0: Two interleaved strands trade foreground and background along a traveling braid.

let letters: el[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #ff836c;
let accent: color = #64f5d2;
let period: int = 5200;
let distance: int = 6;

export function braid_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = t * 360 / period;
  let i = 0;
  while (i < n) {
    let angle = fix((q + i / 2 * 55 + (i % 2) * 180) % 360);
    letters[i].y = by[i] + int(sin(angle) * distance);
    letters[i].alpha = 205 + int(cos(angle) * 50);
    letters[i].color = i % 2 == 0 ? base : accent;
    i++;
  }
}

export function braid_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 8);
  t = 0;

  paint();
}

export function braid_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
