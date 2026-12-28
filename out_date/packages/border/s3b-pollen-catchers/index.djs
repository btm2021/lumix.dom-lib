// border/s3b-pollen-catchers 0.1.0: Cup marks fill and tip in staggered order as golden flecks pass along an opaque LED border.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 10200;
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
  return i == 0 ? #393144 : i == 1 ? #6b5362 : i == 2 ? #b48765 : i == 3 ? #dbb052 : #f1e7a3;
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
  let s=0;
  while(s<4){
    let L=s%2==0?W:H;let n=clamp(L/18,2,18);let i=0;
    while(i<n){
      let a=muldiv(i*2+1,L,2*n);let t=(phi+i*58+s*57)%360;
      let lean=t>250?(t-250)/28:0;
      ridge(s,a-4+lean,1,9,2,1);
      ridge(s,a-4,3,2,4,2);ridge(s,a+4+lean,3,2,4,2);
      ridge(s,a-2+lean,3,6,clamp(t/56,1,4),t>264?3:4);
      if(t>265){ridge(s,a+2+(t-265)/15,6,2,1,4);}
      i++;
    }
    s++;
  }
}
