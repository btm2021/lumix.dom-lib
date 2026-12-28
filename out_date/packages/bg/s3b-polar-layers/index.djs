// bg/s3b-polar-layers 0.1.0: Broad polar cloud layers cross a softly lit blue landscape above a faint reflected low sky.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 15000;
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
  return i == 0 ? #101a30 : i == 1 ? #25344d : i == 2 ? #314863 : i == 3 ? #426681 : #608698;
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
  clear(#101a30);
  box(0,H*4/5,W,H/5,1);
  let i=0;
  while(i<36){
    let x=muldiv(i,W,36);let w=muldiv(i+1,W,36)-x;
    let a=tri(i*18+phi)/58;let b=tri(i*24+360-phi)/42;
    let c=tri(55*i+phi*3)/60;
    box(x,5+a,w,2+b/2,1);box(x,11+b,w,2,2);
    if(a+c>2){box(x,6+a,w,2,3);}
    box(x,H-9+c,w,2+b/2,2);
    if(c==1){box(x,H-6,w,1,4);}
    i++;
  }
}
