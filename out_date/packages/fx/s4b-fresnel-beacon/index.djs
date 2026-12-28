// fx/s4b-fresnel-beacon 0.1.0: Concentric Fresnel rings pass light through radial sectors rather than blinking as a single disk.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12340;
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
  return i == 0 ? #222235 : i == 1 ? #3f3547 : i == 2 ? #5b4a59 : i == 3 ? #816669 : #b5947c;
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
 clear(#222235);let x=W/2;let y=H/2;let k=3;
 while(k<=17){let p=0;while(p<16){let a=p*22;let u=int(cos(fix(a))*k*2);let v=int(sin(fix(a))*k);
 let t=(phi+a+31*k)%360;box(x+u,y+v,2,2,t<85?4:t<175?3:1);p++;}k+=4;}
 box(x-3,y-3,6,6,4);
}
