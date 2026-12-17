// bg/s4b-twin-harbour-bends 0.1.0: Opposite breakwaters curve inward and leave a stable deep central basin for the headline.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 13200;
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
  return i == 0 ? #111f29 : i == 1 ? #1f3a3e : i == 2 ? #315454 : i == 3 ? #47766e : #70a38a;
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
  clear(#111f29);
  let j=0;
  while(j<28){
    let y=muldiv(j,H,28);let h=muldiv(j+1,H,28)-y;
    let b=8+muldiv((j-14)*(j-14),W,950);
    let u=tri(phi+j*45)/45;
    let v=tri(360-phi+j*31)/46;
    box(0,y,b+u,h,1);
    box(W-b-v,y,b+v,h,1);
    box(b+u,y,3,h,u>2?3:2);
    box(W-b-v-3,y,3,h,v>2?3:2);
    if(j%5==0){box(b+u+2,y,4,h,4);box(W-b-v-5,y,4,h,4);}
    j++;
  }
}
