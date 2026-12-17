// fx/s4b-sluice-surge 0.1.0: Paired control gates release a segmented surge one gate at a time across the canvas.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9400;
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
 clear(#181e34);let j=0;
 while(j<4){let x=muldiv(2*j+1,W,8);let t=(phi+j*78)%360;
 let d=tri(t)/10;box(x-9,H/3-d,3,24,2);box(x+9,H/3-d,3,24,2);
 box(x-7,H/3-d,15,3,4);box(x-7,H*3/4,15,2,1);
 if(t>124){let k=0;while(k<4){let v=muldiv(k,H,18);box(x-6+(k%2),H/2+v,13-(k%2)*3,3,2+k%2);k++;}}
 j++;}
}
