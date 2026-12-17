// bg/s3b-karst-channel 0.1.0: Layered karst silhouettes drift over the river line while broken reflections shimmer below the headline.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 13500;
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
  return i == 0 ? #070e1a : i == 1 ? #101e30 : i == 2 ? #223c47 : i == 3 ? #2f5b62 : #4c7373;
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
  clear(#070e1a);
  let n=32;let i=0;
  while(i<n){
    let x=muldiv(i,W,n);let w=muldiv(i+1,W,n)-x;
    let back=H/2-muldiv(tri(40*i+phi*2),H,800);
    let fore=H/2+H/8-muldiv(tri(72*i+360-phi),H,950);
    box(x,back,w,H-back,1);
    box(x,fore,w,H-fore,2);
    let r=H/2+H/4+(i*5+phi/24)%8;
    if(i%3!=0){box(x,r,w+i%3,2,3);}
    i++;
  }
}
