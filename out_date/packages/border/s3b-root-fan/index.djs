// border/s3b-root-fan 0.1.0: Fan-shaped rootlets branch sideways when growth reaches their split points on an opaque LED frame.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 13200;
export function setup(w: int, h: int, period: int) {
  W = max(16, w);
  H = max(16, h);
  cycle = clamp(period, 3600, 24000);
  age = 0;
  phi = 0;
}
export function step(dt: time) {
  age = (age + clamp(int(dt), 0, 100)) % cycle;
  phi = muldiv(age, 360, cycle);
}
function tone(i: int): color {
  return i == 0 ? #312739 : i == 1 ? #615044 : i == 2 ? #906a4c : i == 3 ? #b99562 : #d4bd82;
}
function box(x: int, y: int, w: int, h: int, shade: int) {
  let a = clamp(x, 0, W); let b = clamp(y, 0, H);
  let c = clamp(x + w, 0, W); let d = clamp(y + h, 0, H);
  if (a < c && b < d) { fill(a, b, c - a, d - b, tone(shade)); }
}
function ridge(s: int, u: int, d: int, width: int, thick: int, shade: int) {
  let L = s % 2 == 0 ? W : H;
  let a = max(0, u); let b = min(L, u + width);
  let lo = clamp(d, 0, 8); let hi = clamp(d + thick, 0, 8);
  if (hi <= lo || b <= a) { return; }
  let n = b - a; let t = hi - lo; let col = tone(shade);
  if (s == 0) { fill(a, lo, n, t, col); }
  else if (s == 1) { fill(W - hi, a, t, n, col); }
  else if (s == 2) { fill(W - b, H - hi, n, t, col); }
  else { fill(lo, H - b, t, n, col); }
}
function tri(deg: int): int {
  let p = deg % 360;
  if (p < 0) { p += 360; }
  return 180 - abs(p - 180);
}


export function paint() {
  let s=0;
  while(s<4){
    let L=s%2==0?W:H;let n=clamp(L/16,3,16);let i=0;
    ridge(s,0,0,L,1,1);
    while(i<n){
      let a=muldiv(i*2+1,L,2*n);let t=(phi+i*52+s*69)%360;let d=tri(t)/29;
      ridge(s,a,0,2,3,2);
      let j=0;
      while(j<d){
        let f=j/2;
        ridge(s,a-f,2+j,1+f,1,2+(j%2));
        if(j>=2){ridge(s,a+f+1,2+j,2,1,j==d-1?4:3);}
        j++;
      }
      i++;
    }
    s++;
  }
}
