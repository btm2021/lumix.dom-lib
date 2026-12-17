// fx/s4b-phase-rose 0.1.0: Two half-speed directional pointers cross a dark rose of fixed bearings.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12200;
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
 clear(#0d203b);let x=W/2;let y=H/2;let i=0;
 while(i<12){let a=i*30;let u=int(cos(fix(a))*34);let v=int(sin(fix(a))*23);box(x+u-1,y+v-1,3,3,i%3==0?4:2);i++;}
 let a=(phi*2)%360;let b=(360-phi)%360;
 ray(x,y,int(cos(fix(a))*36),int(sin(fix(a))*24),15,3);
 ray(x,y,int(cos(fix(b))*29),int(sin(fix(b))*20),14,4);
 box(x-2,y-2,5,5,2);
}
