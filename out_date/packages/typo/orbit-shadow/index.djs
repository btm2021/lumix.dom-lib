// typo/orbit-shadow 0.1.0: A colored backplate of the headline travels in a tight orbit under the fixed face.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 5400;
let distance: int = 3;

export function orbitshadow_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let angle = fix(t * 360 / period);
  let sx = int(cos(angle) * distance);
  let sy = int(sin(angle) * distance);
  let i = 0;
  while (i < n) {
    if (i % 2 == 0) {
      letters[i].x = bx[i] + sx;
      letters[i].y = by[i] + sy;
    }
    i++;
  }
}

export function orbitshadow_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 1, 5);
  t = 0;

  paint();
}

export function orbitshadow_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
