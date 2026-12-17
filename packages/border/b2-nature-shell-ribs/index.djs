// border/b2-nature-shell-ribs 0.1.0: Closely spaced shell ribs brighten from each hinge as the shell opens in profile on an opaque LED frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 12000;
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
  return k == 0 ? #38334c : k == 1 ? #62516c : k == 2 ? #a88185 : k == 3 ? #d8ab9a : #f6dbac;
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
    let n = clamp(L / 21, 2, 13);
    tile(s, 0, 1, L, 1, 0);
    let i = 0;
    while (i < n) {
      let x = muldiv(i * 2 + 1, L, n * 2);
      let t = (phase + i * 36 + s * 70) % 360;
      let open = 1 + (180 - abs(t - 180)) / 35;
      let j = -3;
      while (j <= 3) {
        let r = abs(j);
        let a = x + muldiv(j, open + 2, 3);
        let tip = 4 + muldiv(open, 4 - r, 4);
        tile(s, a, 3, 2, max(1, tip - 3), r == 0 ? 3 : 2);
        tile(s, a, tip, 2, 1, r < 2 && open >= 3 ? 4 : 3);
        j++;
      }
      tile(s, x - 2, 1, 5, 2, 1);
      i++;
    }
    s++;
  }
}
