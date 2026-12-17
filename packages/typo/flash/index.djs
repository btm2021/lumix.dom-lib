// typo/flash 0.1.0: A single soft white exposure settles into the chosen ink colour on native text.

let letters: el[24];
let n = 0;
let t = 0;
let base: color = #ff8744;
let duration: int = 1150;

export function flash_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let left = 255 - t * 255 / duration;
  let ink = mix(base, #ffffff, fix(left * left / 255) / 255);
  let i = 0;
  while (i < n) {
    letters[i].color = ink;
    i++;
  }
}

export function flash_setup(baseIn: color, durationIn: time) {
  base = baseIn;
  duration = clamp(int(durationIn), 500, 5000);
  t = 0;

  paint();
}

export function flash_step(dt: time) {
  if (t >= duration) { return; }
  t = min(duration, t + clamp(int(dt), 0, 100));
  paint();
}
