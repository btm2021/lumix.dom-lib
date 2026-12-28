// border/b2-geo-slot-labels 0.1.0: Shop shelf label shapes tuck into sprung slots, with stops that move between slots on an opaque LED border.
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
  let s=0;
  while(s<4) {
    let L=s%2==0?W:H;
    let n=clamp(L/18,2,16);
    tile(s,0,7,L,2,2);
    let i=0;
    while(i<n) {
      let a=muldiv(i,L,n); let b=muldiv(i+1,L,n);
      let t=(phase+i*73+s*64)%360;
      let shift=(180-abs(t-180))/54;
      tile(s,a+1,shift,b-a-2,6-shift,t<190?3:1);
      tile(s,a+3,shift+1,2,2,0);
      tile(s,b-5,shift+1,2,2,0);
      tile(s,a+3,6,max(1,b-a-6),1,1);
      if(t<60) { tile(s,a+4,7,4,2,4); }
      i++;
    }
    s++;
  }
}
