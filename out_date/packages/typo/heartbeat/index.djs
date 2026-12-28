// typo/heartbeat 0.1.0: Two rounded beats with a quiet interval tint text without turning the sign off.

let letters: el[24];
let n = 0;
let t = 0;
let base: color = #ff5683;
let accent: color = #fff8c4;
let period: int = 3200;

export function heartbeat_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1000, period);
  let beat = max(0, 256 - abs(q - 140) * 2) + max(0, 182 - abs(q - 390) * 2);
  let tone = mix(base, accent, fix(beat * beat / 256) / 256);
  let i = 0;
  while (i < n) {
    letters[i].color = tone;
    i++;
  }
}

export function heartbeat_setup(baseIn: color, accentIn: color, periodIn: time) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2800, 16000);
  t = 0;

  paint();
}

export function heartbeat_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
