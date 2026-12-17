// fx/s4b-sounding-disk 0.1.0: A stylised clarity disk lowers into water and loses contrast according to a timing loop.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 15400;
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


function disk(x: int, y: int, r: int, c: int) {
 let j=-r;while(j<=r){let w=max(1,r-muldiv(j,j,max(1,r)));box(x-w,y+j,2*w+1,1,c);j++;}
}

export function paint() {
 clear(#0d203b);let x=W/2;let wl=H/3;let y=H/4+muldiv(tri(phi),H/2,180);let r=max(4,H/7);
 box(0,wl,W,H-wl,1);box(0,wl,W,1,3);
 disk(x,y,r,3);let j=-r;
 while(j<=r){let n=max(1,r-muldiv(j,j,max(1,r)));let shade=y+j>wl+10?2:4;
 box(x+(j<0?-n:0),y+j,n,1,shade);j++;}
 box(x-1,2,2,y-1-r,2);
}
