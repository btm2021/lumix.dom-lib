// border/b2-geo-ogee-inlay 0.1.0: A double curved moulding inlay changes which portions of each S-curve catch light on an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 10100;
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
  return k == 0 ? #3c2144 : k == 1 ? #754063 : k == 2 ? #b56083 : k == 3 ? #e58c9e : #fdc8a7;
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
    let n=clamp(L/3,9,75);
    let i=0;
    while(i<n) {
      let a=muldiv(i,L,n); let b=muldiv(i+1,L,n);
      let t=(phase+muldiv(i,1800,n))%360;
      let p=muldiv(i,1440,n)%360;
      let y=3+int(sin(fix(p))*2);
      tile(s,a,y,b-a,2,t<180?3:1);
      tile(s,a,6-y,b-a,1,t<180?0:3);
      if(t<80&&p<72) { tile(s,a,y+2,b-a,1,4); }
      i++;
    }
    s++;
  }
}
