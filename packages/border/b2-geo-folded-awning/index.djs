// border/b2-geo-folded-awning 0.1.0: Pleated awning stripes extend from a dry canopy rail on an opaque LED border.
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
  return k == 0 ? #3e2b42 : k == 1 ? #84505e : k == 2 ? #c87977 : k == 3 ? #f6a489 : #fee3a3;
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
  let n=clamp(W/9,6,28); let i=0;
  tile(0,0,0,W,2,1); tile(2,0,1,W,2,2);
  tile(1,0,0,H,1,1); tile(3,0,0,H,1,1);
  while(i<n) {
    let a=muldiv(i,W,n); let b=muldiv(i+1,W,n);
    let t=(phase+i*35)%360;
    let d=max(2,(180-abs(t-180))/29);
    tile(0,a+1,2,b-a-1,d,i%2==0?3:2);
    tile(0,a+2,d+1,b-a-2,2,i%2==0?4:1);
    if(t>100&&t<220) { tile(2,W-b,3,b-a,2,3); }
    i++;
  }
}
