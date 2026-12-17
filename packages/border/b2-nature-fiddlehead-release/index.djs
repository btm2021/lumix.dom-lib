// border/b2-nature-fiddlehead-release 0.1.0: Curled young fern tips extend from short stems and unfold in opposite pairs on an opaque LED border.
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
  return k == 0 ? #1d3430 : k == 1 ? #346740 : k == 2 ? #4a9657 : k == 3 ? #7dd16c : #cce694;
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
    let n = clamp(L / 17, 2, 15);
    tile(s, 0, 0, L, 1, 0);
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, L, 2 * n);
      let t = (phase + i * 42 + s * 90) % 360;
      let stem = 1 + clamp((180 - abs(t - 180)) / 35, 0, 5);
      let side = i % 2 == 0 ? 1 : -1;
      tile(s, x, 0, 2, stem + 1, 2);
      let j = 0;
      while (j < 6) {
        let a = (j * 52 + t / 4) % 360;
        let r = max(1, (7 - j) * (7 - stem) / 8);
        let dx = int(cos(fix(a)) * r) * side;
        let dy = int(sin(fix(a)) * min(2, r));
        tile(s, x + dx + 2 * side, stem + dy, 2, 2, j < 3 ? 3 : 4);
        j++;
      }
      if (stem >= 3) {
        tile(s, x - 3, stem - 1, 3, 1, 2);
        tile(s, x + 1, stem - 2, 4, 2, 3);
      }
      i++;
    }
    s++;
  }
}
