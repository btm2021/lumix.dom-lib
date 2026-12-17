// border/b2-nature-mangrove-tides 0.1.0: Stilt roots appear and disappear through a rising grid of tidewater on an opaque LED border.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 14000;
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
  return k == 0 ? #323a43 : k == 1 ? #476867 : k == 2 ? #3d9792 : k == 3 ? #7bbc9b : #c5daac;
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
    let n = clamp(L / 18, 2, 17);
    let water = (180 - abs((phase + s * 60) % 360 - 180)) / 30;
    tile(s, 0, 0, L, 1 + water, 1);
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, L, 2 * n);
      let j = 0;
      while (j < 4) {
        let d = 2 * j;
        let stretch = 3 - j;
        tile(s, x - stretch, d, 2, 2, d <= water ? 2 : 4);
        tile(s, x + stretch, d, 2, 2, d <= water ? 2 : 3);
        j++;
      }
      let y = x - 4 + (phase + 53 * i) % 128 / 18;
      tile(s, y, water, 4, 1, 3);
      i++;
    }
    s++;
  }
}
