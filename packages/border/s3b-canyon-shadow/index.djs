// border/s3b-canyon-shadow 0.1.0: Sunlit canyon slots reveal stepped shadows moving at different rates around an opaque LED border.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12400;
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
  return i == 0 ? #411f2f : i == 1 ? #794335 : i == 2 ? #b16a45 : i == 3 ? #df8e5b : #f5c181;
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
    let L=s%2==0?W:H;let n=clamp(L/21,2,14);let i=0;
    while(i<n){
      let a=muldiv(i,L,n);let b=muldiv(i+1,L,n);
      let t=(phi+s*90+i*19)%360;let shift=tri(t)/35;
      ridge(s,a,0,b-a-1,8,2);
      ridge(s,a+2,1,b-a-4,6,1);
      ridge(s,a+2+(t<180?shift:0),2,max(1,b-a-5-shift),4,0);
      ridge(s,a+3+shift,3,2,3,3);
      if(t<130){ridge(s,b-3,1,2,6,4);}
      i++;
    }
    s++;
  }
}
