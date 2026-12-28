// border/b2-nature-heat-refraction 0.1.0: Heat haze displaces edge dashes and their mirage reflections in opposite directions on an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 8800;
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
  return k == 0 ? #361d2c : k == 1 ? #7c362b : k == 2 ? #b45939 : k == 3 ? #f2a052 : #f7de87;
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
    let L = s % 2 == 0 ? W : H;
    tile(s, 0, 0, L, 1, 1);
    let n = clamp(L / 11, 3, 26);
    let i = 0;
    while (i < n) {
      let x = muldiv(i, L, n);
      let b = muldiv(i + 1, L, n);
      let t = (phase + i * 53 + s * 28) % 360;
      let u = int(sin(fix(t)) * 4);
      let late = (t + 100) % 360;
      let v = int(sin(fix(late)) * 3);
      tile(s, x + u, 2 + abs(v) / 2, max(3, b - x - 2), 2, i % 3 == 0 ? 4 : 3);
      tile(s, x - v, 6 + abs(u) / 3, max(2, b - x - 4), 1 + i % 2, 2);
      i++;
    }
    s++;
  }
}
