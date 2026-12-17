// border/b2-nature-lunar-phases 0.1.0: Eight moons wax and wane against sparse crescent reflections along the edges of an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 10100;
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
  return k == 0 ? #16193c : k == 1 ? #283663 : k == 2 ? #5b74aa : k == 3 ? #a7bede : #f4e6af;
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
  tile(0, 0, 1, W, 1, 0);
  tile(2, 0, 1, W, 1, 1);
  let i = 0;
  while (i < 8) {
    let x = muldiv(i * 2 + 1, W, 16);
    let day = (phase + i * 45) % 360;
    let wax = clamp((180 - abs(day - 180)) / 24, 0, 7);
    let row = 0;
    while (row < 7) {
      let cut = max(0, abs(row - 3) - 1);
      tile(0, x - 4 + cut, row + 1, 8 - 2 * cut, 1, 1);
      let crescent = max(0, wax - cut);
      if (day < 180) { tile(0, x + 4 - cut - crescent, row + 1, crescent, 1, wax > 5 ? 4 : 3); }
      else { tile(0, x - 4 + cut, row + 1, crescent, 1, wax > 5 ? 4 : 3); }
      row++;
    }
    tile(2, W - x - wax / 2, 4, wax, 2, wax > 3 ? 3 : 2);
    i++;
  }
  tile(1, H / 2 - 4, 3, 8, 2, 2);
  tile(3, H / 2 - 4, 3, 8, 2, 2);
}
