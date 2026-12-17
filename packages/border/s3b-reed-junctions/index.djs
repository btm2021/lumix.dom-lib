// border/s3b-reed-junctions 0.1.0: Jointed reeds catch low ripples and bow towards neighbouring stems around an opaque LED canvas.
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
  return i == 0 ? #263842 : i == 1 ? #3c6053 : i == 2 ? #57864c : i == 3 ? #92b754 : #d6da72;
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
    let L=s%2==0?W:H;let n=clamp(L/10,3,23);let i=0;
    ridge(s,0,0,L,2,1);
    while(i<n){
      let a=muldiv(i*2+1,L,2*n);let t=(phi+s*73+i*46)%360;
      let lean=int(sin(fix(t))*3);let swell=tri(t)/62;
      ridge(s,a-2,swell,6,1,2);ridge(s,a,1,1,4,2);
      ridge(s,a+lean/2,4,2,2,3);ridge(s,a+lean,6,2,2,4);
      if(t<150){ridge(s,a+lean-2,5,3,1,3);}
      i++;
    }
    s++;
  }
}
