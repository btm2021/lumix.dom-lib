// border/s3b-compass-islets 0.1.0: Compass islets switch their illuminated shore according to a rotating current on an opaque LED rim.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 11900;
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
  return i == 0 ? #182c4d : i == 1 ? #294b6d : i == 2 ? #486e96 : i == 3 ? #66aeb7 : #c7dcbc;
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
    let L=s%2==0?W:H;let n=clamp(L/17,2,16);let i=0;
    ridge(s,0,4,L,1,0);
    while(i<n){
      let x=muldiv(i*2+1,L,2*n);let p=(phi+i*61+s*83)%360;let side=p/90;
      ridge(s,x-4,1,8,6,1);ridge(s,x-2,2,4,4,2);
      ridge(s,x-3,side==0?0:6,7,1,side%2==0?4:3);
      if(side%2==1){ridge(s,side==1?x+4:x-5,2,2,4,4);}
      i++;
    }
    s++;
  }
}
