// typo/reading-lens 0.1.0: A passing reading lens opens the spacing on both sides of its focus and lifts the selected glyph.

let letters: el[24];
let bx: int[24];
let by: int[24];
let n = 0;
let t = 0;
let base: color = #77d0ff;
let accent: color = #ffdf6b;
let period: int = 5500;
let distance: int = 5;

export function readinglens_add(e: el) {
  if (n >= 24) { return; }
  letters[n] = e;
  bx[n] = e.x;
  by[n] = e.y;
  n++;
}

function paint() {
  if (n == 0) { return; }
  let focus = t * (n + 5) * 128 / period - 384;
  let i = 0;
  while (i < n) {
    let delta = i * 128 - focus;
    let near = max(0, 256 - abs(delta));
    letters[i].x = bx[i] + clamp(delta, -112, 112) * near * distance / 16384;
    letters[i].y = by[i] - near * near / 16384;
    letters[i].color = mix(base, accent, fix(near) / 256);
    i++;
  }
}

export function readinglens_setup(baseIn: color, accentIn: color, periodIn: time, distanceIn: int) {
  base = baseIn;
  accent = accentIn;
  period = clamp(int(periodIn), 2000, 16000);
  distance = clamp(distanceIn, 2, 9);
  t = 0;

  paint();
}

export function readinglens_step(dt: time) {
  t = (t + clamp(int(dt), 0, 100)) % period;
  paint();
}
