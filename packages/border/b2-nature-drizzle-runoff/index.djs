// border/b2-nature-drizzle-runoff 0.1.0: Paired raindrop beads merge down side channels and feed ripples at the foot of an opaque LED frame.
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
  return k == 0 ? #101c35 : k == 1 ? #184064 : k == 2 ? #2688b0 : k == 3 ? #62d4ef : #e3f6ed;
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
  tile(0, 0, 0, W, 1, 0);
  tile(2, 0, 1, W, 1, 1);
  let i = 0;
  while (i < 2) {
    let s = i == 0 ? 1 : 3;
    tile(s, 0, 1, H, 2, 1);
    let j = 0;
    while (j < 5) {
      let t = (phase + j * 72 + i * 21) % 360;
      let y = muldiv(t, H - 3, 360);
      if (i == 1) { y = H - 1 - y; }
      let d = t < 150 ? 0 : 2;
      tile(s, y, 5 - d, 3, 2, 2);
      tile(s, y + (i == 0 ? 3 : -3), d + 1, t < 150 ? 3 : 6, 2, t < 250 ? 3 : 4);
      j++;
    }
    let splash = phase % 72;
    let v = splash / 4;
    let x = i == 0 ? 3 + v : W - 6 - v;
    tile(2, x, 3 + splash / 24, 4, 2, splash < 32 ? 4 : 2);
    tile(2, x + (i == 0 ? -4 : 4), 2, 3, 1, 3);
    i++;
  }
}
