// typo/time-strip 0.1.0: A segmented cue strip empties under a fixed title; the title warms as its display interval ends.

let letters: el[24];
let n = 0;
let t = 0;
let base: color = #ffdf68;
let accent: color = #ff7048;
let period: int = 9500;

export function timestrip_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1024, period);
  let remaining = (1024 - q) * (n - 1) / 4;
  let reset = min(255, q * 5);
  let i = 0;
  while (i < n) {
    if (i == 0) {
      let warm = clamp(q - 706, 0, 255);
      letters[i].color = mix(base, accent, fix(min(warm, (1024 - q) * 4)) / 255);
    } else {
      let lit = clamp(remaining - 256 * (i - 1), 0, 255);
      letters[i].alpha = 30 + min(lit, reset) * 225 / 255;
    }
    i++;
  }
}

export function timestrip_setup(baseIn: color, accentIn: color, periodIn: time) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 5000, 30000);
  t = 0;

  paint();
}

export function timestrip_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
