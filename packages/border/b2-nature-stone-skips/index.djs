// border/b2-nature-stone-skips 0.1.0: Pebbles skip in three small arcs, leaving widening dimples along the foot of an opaque LED canvas.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 9800;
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
  return k == 0 ? #1d2845 : k == 1 ? #2a5470 : k == 2 ? #49978a : k == 3 ? #7fd0a0 : #ffe7a7;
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
  tile(0, 0, 1, W, 1, 1);
  tile(1, 0, 1, H, 1, 1);
  tile(3, 0, 1, H, 1, 1);
  tile(2, 0, 1, W, 2, 1);
  let i = 0;
  while (i < 3) {
    let a = muldiv(i, W, 3);
    let b = muldiv(i + 1, W, 3);
    let t = (phase + i * 88) % 360;
    let v = t % 120;
    let x = a + muldiv(t, b - a, 360);
    let y = muldiv(6 - t / 120, 60 - abs(v - 60), 60);
    tile(2, x - 1, 2 + y, 4, 2, 4);
    let j = 1;
    while (j <= 2) {
      let p = a + muldiv(t / 120 * 120 - (j - 1) * 120, b - a, 360);
      let d = v + (j - 1) * 120;
      if (p >= a && d < 174) {
        let r = d / 15;
        tile(2, p - r - 2, d / 60 + 1, 4, 1, j == 1 ? 3 : 2);
        tile(2, p + r, d / 60 + 1, 4, 1, j == 1 ? 3 : 2);
      }
      j++;
    }
    i++;
  }
}
