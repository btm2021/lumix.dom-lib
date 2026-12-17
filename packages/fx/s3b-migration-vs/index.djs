// fx/s3b-migration-vs 0.1.0: Geometric birds exchange their leader in a smooth travelling V flock drawn on an opaque canvas.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 10800;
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
  return i == 0 ? #101d2f : i == 1 ? #304768 : i == 2 ? #5c7fa1 : i == 3 ? #92b5c2 : #e2e2bb;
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
  clear(#101d2f);
  let x=W/2+muldiv(tri(phi)-90,W,520);
  let y=H/2+int(sin(fix(phi))*5);
  let group=(phi/90)%4;
  let i=0;
  while(i<8){
    let index=(i+group)%8;
    let r=(index+1)/2;
    let u=x-r*12;let v=y+(index%2==0?1:-1)*r*4;
    let f=tri(phi*4+i*61)/58;
    box(u-4,v+f,4,2,index==0?3:2);
    box(u,v,3,3,index==0?4:3);
    box(u+3,v+f,4,2,index==0?3:2);
    box(u+2,v+2,2,2,3);
    i++;
  }
}
