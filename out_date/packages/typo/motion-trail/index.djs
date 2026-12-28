// typo/motion-trail 0.1.0: A moving headline leaves three progressively dimmer delayed copies along an eased path.

let letters: el[24];
let bx: int[24];
let n = 0;
let t = 0;
let period: int = 4600;
let distance: int = 25;

export function motiontrail_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let phase = t * 360 / period;
  let i = 0;
  while (i < n) {
    let lag = 3 - i % 4;
    let angle = fix((phase + 360 - lag * 16) % 360);
    letters[i].x = bx[i] + int(sin(angle) * distance);
    letters[i].alpha = lag == 0 ? 255 : 114 - lag * 31;
    i++;
  }
}

export function motiontrail_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 5, 42);
  t = 0;

  paint();
}

export function motiontrail_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
