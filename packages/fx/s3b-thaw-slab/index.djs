// fx/s3b-thaw-slab 0.1.0: An ice slab splits into four blocks; wedge highlights and melt marks reveal gaps without full-screen flashes.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 10400;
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
  return i == 0 ? #0c182b : i == 1 ? #253748 : i == 2 ? #3b6782 : i == 3 ? #69a9bd : #b8e1df;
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
  clear(#0c182b);
  let x=W/2;let y=H/2;let reach=tri(phi)/17;
  let q=0;
  while(q<4){
    let a=q%2==0?-1:1;let b=q<2?-1:1;
    let l=W/6;let h=H/5;
    let ox=x+a*(l/2+reach/2);let oy=y+b*(h/2+reach/3);
    box(ox-l/2,oy-h/2,l,h,1);
    box(ox-l/2+1,oy-h/2+1,l-2,h-2,2);
    box(ox-l/2+2,oy-h/2+1,l-4,2,3);
    let j=0;
    while(j<5){
      box(ox+a*(j-2),oy+j-2,2,2,j==q?4:1);
      j++;
    }
    q++;
  }
}
