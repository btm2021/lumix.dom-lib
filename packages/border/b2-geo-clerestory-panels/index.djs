// border/b2-geo-clerestory-panels 0.1.0: Transom panes illuminate from different mullions as light shifts across a frosted opaque canvas frame.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 9700;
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
  return k == 0 ? #112745 : k == 1 ? #1c5480 : k == 2 ? #347bad : k == 3 ? #69b9d6 : #bdebec;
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
    let L = s%2==0?W:H;
    let j = 0;
    let n = clamp(L/14,3,20);
    tile(s,0,1,L,1,1); tile(s,0,7,L,1,1);
    while (j < n) {
      let x = muldiv(j,L,n);
      let l = muldiv(j+1,L,n)-x;
      let t = (phase+muldiv(j,720,n)+s*82)%360;
      let k = t<180?t/60:5-t/60;
      tile(s,x+2,2,max(2,l-3),5,0);
      tile(s,x+2,3,max(1,l/2-1),3,1+k);
      tile(s,x+l/2+1,3,max(1,l/2-2),3,(j+t/180)%2==0?3:1);
      tile(s,x,1,1,7,2);
      j++;
    }
    s++;
  }
}
