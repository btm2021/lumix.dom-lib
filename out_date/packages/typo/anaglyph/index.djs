// typo/anaglyph 0.1.0: Red and cyan text plates drift out of registration and reunite under a white face.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let period: int = 5600;
let distance: int = 3;

export function anaglyph_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let drift = int(sin(fix(t * 360 / period)) * distance);
  let i = 0;
  while (i < n) {
    let channel = i % 3;
    if (channel != 2) {
      let sign = channel == 0 ? 1 : -1;
      letters[i].x = bx[i] + sign * drift;
      letters[i].y = by[i] + sign * drift / 2;
    }
    i++;
  }
}

export function anaglyph_setup(periodIn: time, distanceIn: int) {
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 1, 6);
  t = 0;

  paint();
}

export function anaglyph_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
