// border/b2-nature-swell-foam 0.1.0: Breaking swells curl into scattered foam cells and retreat along the bottom of an opaque LED border.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 11200;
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
  return k == 0 ? #102c48 : k == 1 ? #24617c : k == 2 ? #288f9d : k == 3 ? #38bfb3 : #e9fdd2;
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
  tile(0, 0, 0, W, 2, 1);
  tile(1, 0, 0, H, 2, 1);
  tile(3, 0, 0, H, 2, 1);
  let n = clamp(W / 6, 8, 44);
  let i = 0;
  while (i < n) {
    let a = muldiv(i, W, n);
    let b = muldiv(i + 1, W, n);
    let t = (phase + muldiv(i, 1080, n)) % 360;
    let d = t < 220 ? t / 38 : (360 - t) / 27;
    tile(2, a, 0, b - a, 2 + d, d > 2 ? 2 : 1);
    tile(2, a, d + 1, b - a, 1, t > 200 && t < 260 ? 4 : 3);
    if (t >= 220 && t < 315) {
      tile(2, a - 2, min(8, 2 + d + i % 3), 1 + i % 3, 1, t < 260 ? 4 : 3);
      tile(2, b - 3, min(8, 3 + d + i % 2), 2, 1, 3);
    }
    if (i % 3 != 0) { tile(0, a, 2, b - a, 1, t < 185 ? 2 : 3); }
    i++;
  }
}
