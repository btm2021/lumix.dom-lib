// typo/neon-flicker 0.1.0: Sequential tube ignition with two soft voltage dips before each letter reaches steady light.

let letters: el[24];
let n = 0;
let t = 0;
let duration: int = 2700;

export function neonflicker_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1000, duration);
  let i = 0;
  while (i < n) {
    let u = clamp(q - (i * 7 % 9) * 36, 0, 712);
    let ignition = min(230, 36 + u * 2);
    let dip = max(0, 128 - abs(u - 195)) + max(0, 74 - abs(u - 422));
    letters[i].alpha = clamp(ignition - dip + max(0, (u - 562) / 6), 24, 255);
    i++;
  }
}

export function neonflicker_setup(durationIn: time) {
  duration = clamp(int(durationIn), 2400, 9000);
  t = 0;

  paint();
}

export function neonflicker_step(dt: time) {
  if (t >= duration) { return; }
  t = min(duration, t + clamp(int(dt), 0, 100));
  paint();
}
