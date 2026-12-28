// border/b2-nature-petal-unfurl 0.1.0: Five petals open from each edge bud, then rotate into a folded silhouette on an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 9100;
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
  return k == 0 ? #442a41 : k == 1 ? #783a62 : k == 2 ? #b75b83 : k == 3 ? #f083a6 : #ffcbba;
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
    let n = clamp(L / 22, 2, 12);
    tile(s, 0, 4, L, 1, 0);
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, L, 2 * n);
      let t = (phase + i * 39 + s * 25) % 360;
      let r = (180 - abs(t - 180)) / 35;
      let j = 0;
      while (j < 5) {
        let a = (t / 2 + 72 * j) % 360;
        let dx = int(cos(fix(a)) * r);
        let dy = int(sin(fix(a)) * min(3, r));
        tile(s, x - 1 + dx, 3 + dy, 3, 3, r < 2 ? 1 : 2 + j % 2);
        j++;
      }
      tile(s, x, 4, 2, 2, r > 3 ? 4 : 3);
      i++;
    }
    s++;
  }
}
