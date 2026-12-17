// bg/s3b-deep-delta-grid 0.1.0: Tidal delta channels widen and narrow across a shaded basin while keeping the center available for copy.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 16500;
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
  return i == 0 ? #101d31 : i == 1 ? #183543 : i == 2 ? #214653 : i == 3 ? #335866 : #476f70;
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
    while(j<9){
      let y=muldiv(j,H,9);let h=muldiv(j+1,H,9)-y;
      let k=(phi+33*i+25*j)%360;let d=abs(j-4);
      let a=tri(i*31+j*j*12+phi);
      box(x,y,w,h,d<2?0:a<96?2:1);
      if(k<180&&d>1){box(x,y,min(w,2+k/75),h,k<56?4:3);}
      j++;
    }
    i++;
  }
}
