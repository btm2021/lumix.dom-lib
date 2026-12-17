// border/s3b-gull-jetties 0.1.0: Small angular gulls move between stationary jetty marks on the rim of an opaque LED canvas.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9600;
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
  return i == 0 ? #153346 : i == 1 ? #254f6d : i == 2 ? #508ca2 : i == 3 ? #9ecbd1 : #e6eaca;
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
    let L=s%2==0?W:H;let n=s%2==0?4:2;let i=0;
    ridge(s,0,1,L,2,1);
    while(i<n){
      let start=muldiv(i,L,n);
      let l=muldiv(i+1,L,n)-start;
      let t=(phi+i*72+s*40)%360;
      let x=start+muldiv(tri(t),max(2,l-9),180)+3;
      let bend=tri(t*3)/60;
      ridge(s,start+2,0,4,3,t<125?2:3);
      ridge(s,x-4,3+bend,3,2,3);
      ridge(s,x-1,4,3,2,4);ridge(s,x+2,3+bend,3,2,3);
      i++;
    }
    s++;
  }
}
