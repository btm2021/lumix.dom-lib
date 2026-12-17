// fx/s3b-river-tributary 0.1.0: Three narrow branching currents merge and then expose synchronised pulse marks downstream.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9300;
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
  return i == 0 ? #101927 : i == 1 ? #25455d : i == 2 ? #347184 : i == 3 ? #57aeb0 : #b1d6ac;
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
  clear(#101927);
  let x0=W/12;let w=W-W/6;let y0=H/2;
  let j=0;
  while(j<3){
    let i=0;
    while(i<25){
      let x=x0+muldiv(i,w,25);
      let stepw=max(1,muldiv(i+1,w,25)-muldiv(i,w,25));
      let y=y0+muldiv(j-1,max(0,16-i)*H,36);
      let p=(phi+720-i*13+j*67)%360;
      box(x,y,stepw,2,1);
      if(p<107){box(x,y,stepw,3,i>=16?4:3);}
      else if(p<160){box(x,y,stepw,2,2);}
      i++;
    }
    j++;
  }
}
