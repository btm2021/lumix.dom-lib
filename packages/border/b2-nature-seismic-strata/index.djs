// border/b2-nature-seismic-strata 0.1.0: Stacked geological strata slide across short fault lines at different speeds on an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 7500;
let colorset = 0;

export function setup(w: int, h: int, period: int, theme: int) {
  W = max(16, w);
  H = max(16, h);
  cycle = clamp(period, 3600, 18000);
  colorset = clamp(theme, 0, 2);
  ages = 0;
  phase = 0;
}

export function step(dt: time) {
  ages = (ages + clamp(int(dt), 0, 100)) % cycle;
  phase = muldiv(ages, 360, cycle);
}

function ink(k: int): color {
  if (colorset == 1) { return k == 0 ? #362033 : k == 1 ? #923443 : k == 2 ? #dc6228 : k == 3 ? #ffb447 : #fff4b2; }
  if (colorset == 2) { return k == 0 ? #122448 : k == 1 ? #235484 : k == 2 ? #4979c8 : k == 3 ? #41bcec : #c7f8f2; }
  return k == 0 ? #351b2d : k == 1 ? #71373b : k == 2 ? #b05a47 : k == 3 ? #dc8653 : #f4b875;
}

// Tile oriented within one side; crop at the camera corners. Bottom and left run in the opposite physical direction.
function tile(s: int, u: int, d: int, span: int, thick: int, tone: int) {
  let along = s % 2 == 0 ? W : H;
  let a = max(0, u);
  let b = min(along, u + span);
  let lo = clamp(d, 0, 9);
  let hi = clamp(d + thick, 0, 9);
  if (hi <= lo || b <= a) { return; }
  let n = b - a;
  let t = hi - lo;
  let c = ink(tone);
  if (s == 0) { fill(a, lo, n, t, c); }
  else if (s == 1) { fill(W - hi, a, t, n, c); }
  else if (s == 2) { fill(W - b, H - hi, n, t, c); }
  else { fill(lo, H - b, t, n, c); }
}


export function paint() {
  let s = 0;
  while (s < 4) {
    let side = s % 2 == 0 ? W : H;
    let n = clamp(side / 23, 2, 12);
    let i = 0;
    while (i < n) {
      let x = muldiv(i, side, n);
      let b = muldiv(i + 1, side, n);
      let t = (phase + 67 * i + 36 * s) % 360;
      let shear = (180 - abs(t - 180)) / 45;
      tile(s, x, 1 + shear / 2, b - x - 1, 2, 2);
      tile(s, x + shear, 3, max(2, b - x - 2 - shear), 2, 1);
      tile(s, x, 5, b - x - 1, 3, 0);
      tile(s, b - 3, shear, 2, 7 - shear, shear > 2 ? 4 : 3);
      i++;
    }
    s++;
  }
}
