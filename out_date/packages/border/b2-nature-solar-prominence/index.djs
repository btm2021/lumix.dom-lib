// border/b2-nature-solar-prominence 0.1.0: Fiery arc pairs rise and collapse around fixed sunspots on an opaque LED frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 6800;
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
  return k == 0 ? #452028 : k == 1 ? #9c341e : k == 2 ? #e15419 : k == 3 ? #ff991d : #ffe175;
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
    tile(s, 0, 0, side, 2, 1);
    let n = s % 2 == 0 ? 5 : 2;
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, side, 2 * n);
      let t = (phase + i * 44 + s * 62) % 360;
      let r = clamp((164 - abs(t - 180)) / 26, 0, 6);
      let j = -5;
      while (j <= 5) {
        let d = clamp(r - j * j / max(2, 9 - r), 0, 6);
        tile(s, x + j * 2, 1 + d, 2, 2, d >= r - 1 && r > 2 ? 4 : d >= 2 ? 3 : 2);
        j++;
      }
      tile(s, x - 3, 0, 6, 2, 0);
      i++;
    }
    s++;
  }
}
