// border/b2-geo-rowhouse-silhouettes 0.1.0: Tiny house profiles swap lighting between paired doors and roofs on an opaque LED border.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 12200;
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
  return k == 0 ? #2c2d3f : k == 1 ? #514d66 : k == 2 ? #918698 : k == 3 ? #c0b4c7 : #f3debc;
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
  let s=0;
  while(s<4) {
    let L=s%2==0?W:H;
    let n=clamp(L/15,2,15);
    tile(s,0,0,L,1,1);
    let i=0;
    while(i<n) {
      let a=muldiv(i,L,n);
      let b=muldiv(i+1,L,n);
      let x=(a+b)/2;
      let t=(phase+i*61+s*52)%360;
      let h=i%3;
      tile(s,a+1,1,b-a-2,5+h,1);
      tile(s,x-3,2,3,3,t<135?4:0);
      tile(s,x+1,2,2,3,t>=135&&t<270?3:0);
      tile(s,a+1,5+h,b-a-2,1,2);
      tile(s,x-3,6+h,6,1,t>=270?4:2);
      tile(s,x-1,7+h,2,1,3);
      i++;
    }
    s++;
  }
}
