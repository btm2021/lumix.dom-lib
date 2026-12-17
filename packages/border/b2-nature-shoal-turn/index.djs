// border/b2-nature-shoal-turn 0.1.0: Three small fish shoals turn as a group, fork their tails and regroup around an opaque LED frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 10200;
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
  return k == 0 ? #102942 : k == 1 ? #285877 : k == 2 ? #249a9c : k == 3 ? #57ceb4 : #dbebac;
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
    tile(s, 0, 6, L, 1, 0);
    let ox = muldiv(180 - abs((phase + s * 57) % 360 - 180), L, 180);
    let side = (phase + s * 57) % 360 < 180 ? 1 : -1;
    let n = s % 2 == 0 ? 3 : 1;
    let i = 0;
    while (i < n) {
      let x = (ox + i * L / n) % L;
      let beat = (phase / 26 + i + s) % 2;
      let j = 0;
      while (j < 4) {
        let p = x - side * j * 7;
        let d = 2 + (j % 3 == 0 ? 2 : 0) + (beat == 1 ? 1 : 0);
        tile(s, p - 2, d, j == 0 ? 7 : 6, 2, j == 0 ? 4 : 3);
        tile(s, p - 2 - side * 2, d - beat, 2, 3, 2);
        tile(s, p + side, d - 1, 2, 1, 3);
        j++;
      }
      i++;
    }
    s++;
  }
}
