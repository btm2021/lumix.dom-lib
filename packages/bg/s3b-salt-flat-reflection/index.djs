// bg/s3b-salt-flat-reflection 0.1.0: Geometric salt flats reflect a moving horizon in sparse plates and seams under the headline.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14000;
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
  return i == 0 ? #152032 : i == 1 ? #263c49 : i == 2 ? #385762 : i == 3 ? #536d76 : #769098;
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
  clear(#152032);
  let row=0;
  while(row<4){
    let a=H/2+muldiv(row*row,H,28);
    let h=muldiv(2*row+1,H,28);
    let n=11-row*2;let i=0;
    while(i<n){
      let x=muldiv(i,W,n);let w=muldiv(i+1,W,n)-x;
      let p=(phi+44*i+81*row)%360;
      box(x,a,w,h,1+row%2);box(x,a,w,1,p<127?3:2);
      if(p<73){box(x+w/4,a+1,w/2,2,4);}
      i++;
    }
    row++;
  }
}
