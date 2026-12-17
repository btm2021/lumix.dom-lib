// fx/s4b-depth-cone 0.1.0: Triangular sonar tiles fan out to expose a staggered underwater target before closing again.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 8800;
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
  return i == 0 ? #0d203b : i == 1 ? #182c52 : i == 2 ? #305274 : i == 3 ? #4e7691 : #76a1b0;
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


function ray(x: int, y: int, dx: int, dy: int, segments: int, c: int) {
 let i=0;while(i<=segments){box(x+muldiv(dx,i,segments),y+muldiv(dy,i,segments),2,2,c);i++;}
}

export function paint() {
 clear(#0d203b);let x=W/2;let base=8;
 let n=3+tri(phi)/23;let j=-5;
 while(j<=5){let d=tri(phi+j*38)/24;
 if(abs(j)<n){ray(x,base,j*9,H*3/4,16,abs(j)<d?3:1);}
 box(x+j*9-2,H*3/4+4,4,3,d>5?4:2);j++;}
 box(x-3,base-1,6,4,4);
}
