// fx/s4b-current-vectors 0.1.0: A small grid of arrows rotates independently according to a slow model current field.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14400;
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
  return i == 0 ? #111f29 : i == 1 ? #1f3a3e : i == 2 ? #315454 : i == 3 ? #47766e : #70a38a;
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
 clear(#111f29);let j=0;
 while(j<3){let y=muldiv(2*j+1,H,6);let i=0;
 while(i<9){let x=muldiv(2*i+1,W,18);let a=(phi+j*54+i*29)%360;
 let dx=int(cos(fix(a))*7);let dy=int(sin(fix(a))*5);
 ray(x-dx/2,y-dy/2,dx,dy,4,2);box(x+dx/2-1,y+dy/2-1,3,3,a<110?4:3);
 i++;}j++;}
}
