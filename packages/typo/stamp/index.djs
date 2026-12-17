// typo/stamp 0.1.0: A single offset press seats the text and dissipates a short two-pixel recoil.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let duration: int = 1000;

export function stamp_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let q = muldiv(t, 1000, duration);
  let recoil = q < 400 ? (q - 400) * 8 / 400 : int(sin(fix((q - 400) * 720 / 600)) * 2);
  let shift = q < 400 ? 2 : max(0, (800 - q) / 200);
  let i = 0;
  while (i < n) {
    letters[i].x = bx[i] + shift;
    letters[i].y = by[i] + recoil;
    letters[i].alpha = min(255, q * 255 / 400);
    i++;
  }
}

export function stamp_setup(durationIn: time) {
  duration = clamp(int(durationIn), 800, 3000);
  t = 0;

  paint();
}

export function stamp_step(dt: time) {
  if (t >= duration) { return; }
  t = min(duration, t + clamp(int(dt), 0, 100));
  paint();
}
