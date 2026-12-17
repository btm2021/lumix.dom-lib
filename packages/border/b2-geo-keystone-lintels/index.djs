// border/b2-geo-keystone-lintels 0.1.0: Block lintels compress inward while lit keystones lock each segmented arch on an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 7600;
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
  return k == 0 ? #473231 : k == 1 ? #77513d : k == 2 ? #ac764a : k == 3 ? #d6a962 : #f8db9c;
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
  while (s <= 2) {
    tile(s,0,1,W,2,1);
    let i = 0;
    while (i < 6) {
      let x = muldiv(i*2+1,W,12);
      let t = (phase+i*50+63*s)%360;
      let d = (180-abs(t-180))/46;
      let j = -3;
      while (j <= 3) {
        let h = max(0,5-abs(j));
        tile(s,x+j*(5+d/2)-2,h,4,3,j==0?4:2+abs(j)%2);
        j++;
      }
      i++;
    }
    s += 2;
  }
  tile(1,0,1,H,2,1); tile(3,0,1,H,2,1);
}
