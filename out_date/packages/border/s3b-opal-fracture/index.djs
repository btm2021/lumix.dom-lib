// border/s3b-opal-fracture 0.1.0: Opalescent triangular facets seem to refract along shifting diagonal joins on an opaque LED edge.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 8800;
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
  return i == 0 ? #172642 : i == 1 ? #3e5689 : i == 2 ? #597d9f : i == 3 ? #8dbdb4 : #d9e0b9;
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
    let L=s%2==0?W:H;let n=clamp(L/11,3,24);let i=0;
    while(i<n){
      let a=muldiv(i,L,n);let l=muldiv(i+1,L,n)-a;let t=(phi+i*47+s*74)%360;
      let j=0;
      while(j<4){
        let depth=(i%2==0?j:3-j)*2;let w=clamp((j+1)*l/5+tri(t)/65,1,l-1);
        ridge(s,a,depth,w,2,j==t/90?4:2);
        ridge(s,a+w,depth,l-w-1,2,t<180?1:3);
        j++;
      }
      i++;
    }
    s++;
  }
}
