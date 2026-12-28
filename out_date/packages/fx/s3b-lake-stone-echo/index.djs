// fx/s3b-lake-stone-echo 0.1.0: Three concentric wakes stretch asymmetrically after a stone crosses a narrow lake band.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9700;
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
  return i == 0 ? #0f1c30 : i == 1 ? #29465d : i == 2 ? #437991 : i == 3 ? #6ab6b8 : #b2d6bb;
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
  clear(#0f1c30);
  box(W/10,H/2-1,4*W/5,4,1);
  let x=W/5+muldiv(phi,3*W/5,360);let y=H/2;
  let d=tri(phi*3)/18;
  box(x-3,y-d-2,6,4,4);
  let j=0;
  while(j<3){
    let r=(phi+120*j)%360/21;
    let anchor=x-r*2;
    let i=-4;
    while(i<=4){
      let off=muldiv(i,r+4,4);
      let dy=muldiv(4-abs(i),r+3,16);
      box(anchor+off,y-dy,3,1,r<7?4:2);
      box(anchor+off,y+dy,2,2,r<10?3:1);
      i++;
    }
    j++;
  }
}
