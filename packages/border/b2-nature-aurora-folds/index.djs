// border/b2-nature-aurora-folds 0.1.0: Hinged aurora folds unfurl from the top and close from the bottom of an opaque LED frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 8200;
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
  return k == 0 ? #0a2f36 : k == 1 ? #166858 : k == 2 ? #249762 : k == 3 ? #40db94 : #b6f6c7;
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
    if (s % 2 == 0) {
      let n = clamp(side / 6, 6, 45);
      let i = 0;
      while (i < n) {
        let a = muldiv(i, side, n);
        let b = muldiv(i + 1, side, n);
        let f = (muldiv(i, 1440, n) + (s == 0 ? phase : 360 - phase)) % 360;
        let d = clamp((180 - abs(f - 180)) / 30, 0, 6);
        let hinge = (phase + 16 * (i % 7)) % 360;
        tile(s, a, 0, b - a, d + 2, hinge < 110 ? 1 : 2);
        tile(s, a, d + 1, b - a, 1, hinge < 110 ? 3 : 4);
        tile(s, a, 1, max(1, b - a - 1), 1, 0);
        i++;
      }
    } else {
      tile(s, 0, 0, side, 2, 1);
      let y = muldiv(180 - abs(phase - 180), side, 180);
      tile(s, y - 5, 1, 10, 2, 3);
    }
    s++;
  }
}
