// fx/s4b-gate-line-bearing 0.1.0: Three moving horizontal bearing bars adjust their lengths toward a marked harbour gate.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 11500;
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
  return i == 0 ? #181e34 : i == 1 ? #2e3348 : i == 2 ? #515362 : i == 3 ? #726f73 : #a19989;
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
 clear(#181e34);let x=W*3/4;box(x,H/4,5,H/2,2);
 let j=0;while(j<3){let y=muldiv(j*2+2,H,8);
 let p=(phi+j*73)%360;let reach=muldiv(tri(p),W/2,180);
 box(x-reach,y,reach,3,1+j%2);box(x-reach-1,y-1,4,5,4);
 if(reach>W/4){box(x-3,y-1,8,2,3);}j++;}
}
