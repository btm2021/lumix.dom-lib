// border/b2-nature-vine-tendrils 0.1.0: Climbing vine hooks coil in alternate directions past small fixed nodes on an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 10800;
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
  return k == 0 ? #213a2d : k == 1 ? #397641 : k == 2 ? #65a63b : k == 3 ? #9ccc44 : #f3e653;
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
    let n = clamp(L / 24, 2, 12);
    tile(s, 0, 2, L, 2, 1);
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, L, n * 2);
      let dir = i % 2 == 0 ? -1 : 1;
      let t = (phase + i * 42 + s * 34) % 360;
      let radius = 1 + (180 - abs(t - 180)) / 44;
      tile(s, x - 1, 1, 4, 4, 3);
      let j = 0;
      while (j < 8) {
        let u = t / 3 + j * 27;
        let a = int(cos(fix(u)) * radius) + radius;
        let b = int(sin(fix(u)) * 2);
        tile(s, x + 2 * dir + dir * a, 5 + b, 2, 2, j < 3 ? 4 : 2 + j % 2);
        j++;
      }
      i++;
    }
    s++;
  }
}
