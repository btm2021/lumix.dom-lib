// typo/spiral-in 0.1.0: Each letter follows a shrinking spiral into its typeset position, then locks in place.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let duration: int = 3200;
let distance: int = 10;

export function spiralin_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let radius = distance * (duration - t) / duration;
  let i = 0;
  while (i < n) {
    let angle = fix((t * 360 / duration + i * 57) % 360);
    letters[i].x = bx[i] + int(cos(angle) * radius);
    letters[i].y = by[i] + int(sin(angle) * radius);
    letters[i].alpha = 75 + t * 180 / duration;
    i++;
  }
}

export function spiralin_setup(durationIn: time, distanceIn: int) {
  duration = clamp(int(durationIn), 2200, 8000);
  distance = clamp(distanceIn, 2, 12);
  t = 0;

  paint();
}

export function spiralin_step(dt: time) {
  if (t >= duration) { return; }
  t = min(duration, t + clamp(int(dt), 0, 100));
  paint();
}
