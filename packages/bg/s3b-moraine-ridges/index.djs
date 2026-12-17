// bg/s3b-moraine-ridges 0.1.0: Successive glacial moraine silhouettes descend through three parallax planes along the lower background.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14700;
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
  return i == 0 ? #111b2a : i == 1 ? #1e3142 : i == 2 ? #2e4251 : i == 3 ? #3d5565 : #526d7b;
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
  clear(#111b2a);
  let i=0;
  while(i<36){
    let x=muldiv(i,W,36);let w=muldiv(i+1,W,36)-x;let j=0;
    while(j<3){
      let p=(phi*(j+1)+44*i+59*j)%360;
      let v=tri(p*2)+tri(91*i+p);
      let y=H/2+j*4-v/39;
      box(x,y,w,H-y,j+1);
      if((i+j)%7==0){box(x,y,w,1,4);}
      j++;
    }
    i++;
  }
}
