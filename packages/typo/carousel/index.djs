// typo/carousel 0.1.0: Three short labels orbit on an ellipse; the nearest one brightens and the rear one recedes.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 11500;
let distance: int = 49;

export function carousel_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let deg = t * 360 / period;
  let i = 0;
  while (i < n) {
    let theta = fix((deg + i * 360 / n) % 360);
    let depth = sin(theta);
    letters[i].x = bx[i] + int(cos(theta) * distance);
    letters[i].y = by[i] + int(depth * 17);
    letters[i].alpha = 130 + int(depth * 125);
    i++;
  }
}

export function carousel_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 8000, 24000);
  distance = clamp(distanceIn, 24, 65);
  t = 0;

  paint();
}

export function carousel_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
