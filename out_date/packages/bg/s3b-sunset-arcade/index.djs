// bg/s3b-sunset-arcade 0.1.0: Rows of countryside shelter arches cast differently paced sunset stripes across the lower background.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 15600;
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
  return i == 0 ? #1c1829 : i == 1 ? #322538 : i == 2 ? #4e3441 : i == 3 ? #694750 : #8c6060;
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
  clear(#1c1829);
  let i=0;
  while(i<38){
    let x=muldiv(i,W,38);let w=muldiv(i+1,W,38)-x;
    let r=abs(i%9-4);
    let y=H/2+muldiv(r*r,H,180);
    box(x,y,w,H-y,1);
    box(x,y,w,2,2);
    let t=tri(phi+39*i);
    box(x,y+4+t/55,w,3+i%4,t<108?3:4);
    i++;
  }
}
