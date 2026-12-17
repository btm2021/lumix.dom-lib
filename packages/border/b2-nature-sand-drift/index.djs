// border/b2-nature-sand-drift 0.1.0: Low wind-shaped ridges shed bright grains across the rim of an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 9400;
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
  return k == 0 ? #241923 : k == 1 ? #593323 : k == 2 ? #9d5632 : k == 3 ? #d89549 : #f9d079;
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
    let n = clamp(side / 3, 6, 70);
    let i = 0;
    while (i < n) {
      let a = muldiv(i, side, n);
      let b = muldiv(i + 1, side, n);
      let crest = (muldiv(i, 1440, n) + 360 - phase) % 360;
      let r = crest < 238 ? crest / 41 : (360 - crest) / 23;
      tile(s, a, 0, b - a, r + 1, 1);
      tile(s, a, r, b - a, 1, r >= 4 ? 3 : 2);
      if (crest > 245 && crest < 305 && (i * 7 % 11 + phase / 17) % 4 == 0) {
        tile(s, a, r + 2, 1, 1, 4);
      }
      i++;
    }
    s++;
  }
}
