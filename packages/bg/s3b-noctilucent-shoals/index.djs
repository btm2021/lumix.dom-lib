// bg/s3b-noctilucent-shoals 0.1.0: Distant ice-blue clouds shift through a stepped upper sky without whole-canvas flashes.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12800;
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
  return i == 0 ? #100f27 : i == 1 ? #1d2040 : i == 2 ? #2a3558 : i == 3 ? #3d5c76 : #57849b;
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
  clear(#100f27);
  let i=0;
  while(i<28){
    let x=muldiv(i,W,28);let w=muldiv(i+1,W,28)-x;let j=0;
    while(j<3){
      let p=tri(i*29+j*75+phi+j*phi/2);
      let y=muldiv(j+1,H,10)+(p/45);
      let glow=(phi+i*34+j*125)%360;
      box(x,y,w,2+p/58,j==2?1:2);
      if(glow>90&&glow<239){box(x,y,w,1,3);}
      if(glow>150&&glow<186){box(x,y-1,w,1,4);}
      j++;
    }
    i++;
  }
}
