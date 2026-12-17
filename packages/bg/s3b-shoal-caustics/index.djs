// bg/s3b-shoal-caustics 0.1.0: Moving paired light bands intersect over a muted underwater background without obscuring the headline.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12000;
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
  return i == 0 ? #0a182c : i == 1 ? #122b40 : i == 2 ? #18425a : i == 3 ? #286174 : #42818d;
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
  let i=0;
  while(i<24){
    let x=muldiv(i,W,24);let w=muldiv(i+1,W,24)-x;let j=0;
    while(j<8){
      let y=muldiv(j,H,8);let h=muldiv(j+1,H,8)-y;
      let a=tri(i*35+j*31+phi);let b=tri(i*31-j*57-phi);
      box(x,y,w,h,a<52&&b<55?4:a<95||b<90?2:j>4?1:0);
      j++;
    }
    i++;
  }
}
