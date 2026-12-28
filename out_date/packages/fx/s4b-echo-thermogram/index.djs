// fx/s4b-echo-thermogram 0.1.0: An emitted square echo repeats over recent columns with gradually decreasing height and colour.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9800;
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
 clear(#222235);let i=0;
 while(i<31){let x=muldiv(i,W,31);let w=muldiv(i+1,W,31)-x;
 let phase=(phi+360-i*10)%90;
 let d=phase<46?muldiv(31-i,H/3,31):2;
 box(x,H/2-d,w,max(1,d),i<7?3:i<16?2:1);box(x,H/2-d,w,1,d>8?4:2);
 if(i%6==0){box(x,H/2+4,w/2,4,2);}
 i++;}
}
