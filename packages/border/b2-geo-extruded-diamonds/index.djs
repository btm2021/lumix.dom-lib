// border/b2-geo-extruded-diamonds 0.1.0: Extruded diamond profiles rise with a short asymmetric shadow on an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 9100;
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
  let s=0;
  while(s<4) {
    let L=s%2==0?W:H;
    let n=clamp(L/16,2,18);
    let i=0;
    while(i<n) {
      let x=muldiv(i*2+1,L,2*n);
      let t=(phase+i*68+s*46)%360;
      let shift=(180-abs(t-180))/47;
      let j=0;
      while(j<7) {
        let r=4-abs(j-3);
        let skew=t<180?shift:-shift;
        tile(s,x+skew-r,j+1,2*r,1,1);
        tile(s,x-r,j,2*r,1,j<4?3:2);
        j++;
      }
      tile(s,x-1,2,2,2,4);
      i++;
    }
    s++;
  }
}
