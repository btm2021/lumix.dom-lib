// border/b2-nature-spillway-veils 0.1.0: A fall divides into ribbons down both sides, then fans into two shallow basins on an opaque LED frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 6600;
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
  return k == 0 ? #143043 : k == 1 ? #1b5b79 : k == 2 ? #2c8eaf : k == 3 ? #64d5e8 : #d7f9e8;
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
  tile(0, 0, 2, W, 2, 1);
  tile(2, 0, 0, W, 2, 1);
  let s = 1;
  while (s <= 3) {
    tile(s, 0, 0, H, 2, 2);
    tile(s, 0, 3, H, 2, 1);
    tile(s, 0, 6, H, 1, 0);
    let i = 0;
    while (i < 10) {
      let t = (phase + i * 36) % 360;
      let y = muldiv(t, H + 6, 360);
      let lane = i % 3;
      if (s == 3) { y = H + 2 - y; }
      tile(s, y - 9, lane * 2, 11, 2, lane == 0 ? 4 : 3);
      i++;
    }
    let a = 0;
    while (a < 3) {
      let r = ((phase + a * 120) % 360) / 15;
      let width = max(3, muldiv(W, r, 170));
      let origin = s == 1 ? 0 : W - width;
      tile(2, origin, 2 + a * 2, width, 2, r < 10 ? 4 : r < 17 ? 3 : 2);
      a++;
    }
    s += 2;
  }
}
