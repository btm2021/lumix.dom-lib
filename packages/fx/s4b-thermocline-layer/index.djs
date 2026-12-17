// fx/s4b-thermocline-layer 0.1.0: Four temperature probes move through a thermal interface and change their trail on crossing.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12700;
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


export function paint() {
 clear(#0d203b);let j=0;
 while(j<27){let x=muldiv(j,W,27);let l=muldiv(j+1,W,27)-x;let y=H/2+tri(j*46)/27;
 box(x,y,l,2,2);box(x,y+4,l,H-y-4,1);j++;}
 j=0;while(j<4){let x=muldiv(j*2+1,W,8);let y=muldiv(tri(phi+j*76),H-9,180);
 let pivot=H/2+tri(muldiv(x,27,W)*46)/27;
 box(x,y,3,8,y>pivot?4:3);box(x-2,y+7,7,3,4);j++;}
}
