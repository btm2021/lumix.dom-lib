// fx/s3b-blossom-calendar 0.1.0: A flower opens in quadrant order with progressively longer petals and a small rhythmic center badge.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 10100;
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
  return i == 0 ? #1f1f30 : i == 1 ? #4e3049 : i == 2 ? #895066 : i == 3 ? #d17f91 : #f3c397;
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
  clear(#1f1f30);
  let x=W/2;let y=H/2;
  let a=0;
  while(a<8){
    let t=(phi+a*31)%360;
    let lenv=3+tri(t)/16;
    let theta=a*45;
    let i=0;
    while(i<lenv){
      let p=x+int(cos(fix(theta))*i*2);let q=y+int(sin(fix(theta))*i);
      let thick=clamp((lenv-i)/3,1,4);
      box(p-thick,q-thick,thick*2,thick*2,t<125?2:3);
      i++;
    }
    box(x+int(cos(fix(theta))*lenv*2)-1,y+int(sin(fix(theta))*lenv)-1,3,3,t<175?3:4);
    a++;
  }
  box(x-3,y-3,6,6,4);
  box(x-1,y-1,2,2,1);
}
