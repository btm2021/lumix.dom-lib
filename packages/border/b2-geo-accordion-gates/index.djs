// border/b2-geo-accordion-gates 0.1.0: Accordion grille segments pivot to meet in a lattice, then retract unevenly around an opaque LED rim.
// Coordinates run along each side; d is measured inward from the outside edge.
let W = 192;
let H = 64;
let ages = 0;
let phase = 0;
let cycle = 11500;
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
    let n=clamp(L/16,3,18);
    let i=0;
    while(i<n) {
      let origin=muldiv(i,L,n);
      let t=(phase+i*43+s*49)%360;
      let reach=1+(180-abs(t-180))/40;
      let j=0;
      while(j<7) {
        let d=min(j,6-j);
        let u=muldiv(j,reach,4);
        tile(s,origin+2+u,d,2,2,2);
        tile(s,origin+2+u,7-d,2,2,3);
        tile(s,origin+10-u,d,2,2,3);
        tile(s,origin+10-u,7-d,2,2,2);
        j++;
      }
      tile(s,origin+7,4,2,1,t<120?4:1);
      i++;
    }
    s++;
  }
}
