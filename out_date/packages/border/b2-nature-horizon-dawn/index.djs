// border/b2-nature-horizon-dawn 0.1.0: A sun climbs above the lower border and warms stepped horizon strips on an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 10400;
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
  return k == 0 ? #231634 : k == 1 ? #47233d : k == 2 ? #9b3949 : k == 3 ? #ec794f : #ffc170;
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
  let rise = clamp(170 - abs(phase - 180), 0, 160);
  let y = muldiv(rise, 5, 160);
  let i = 0;
  while (i < 16) {
    let a = muldiv(i, W, 16);
    let b = muldiv(i + 1, W, 16);
    let lit = 2 * abs(i - 7) < rise / 10;
    tile(2, a, 0, b - a, 2, lit ? 3 : 1);
    let led = max(0, y - abs(i - 7) / 3);
    tile(2, a, 2, b - a, 1 + led / 2, lit ? 2 : 0);
    if (i % 2 == 0) {
      tile(0, a + i % 3, 3 + i % 3, max(2, b - a - 3), 2, lit ? 2 : 1);
    }
    i++;
  }
  tile(2, W / 2 - 6, y, 12, 2, 3);
  tile(2, W / 2 - 4, y + 1, 8, 3, 4);
  tile(2, W / 2 - 2, y + 3, 4, 1, 4);
  tile(1, 0, 0, H, 1, 1);
  tile(3, 0, 0, H, 1, 1);
}
