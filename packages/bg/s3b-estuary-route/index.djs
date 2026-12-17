// bg/s3b-estuary-route 0.1.0: A dark estuary splits into two flowing side arms crossed by slow narrow streammarks behind the title.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 11800;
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
  return i == 0 ? #0d1526 : i == 1 ? #15263b : i == 2 ? #213f55 : i == 3 ? #2b6172 : #528892;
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
  clear(#0d1526);
  let i=0;
  while(i<30){
    let x=muldiv(i,W,30);let w=muldiv(i+1,W,30)-x;
    let y=H/2-H/8+tri(i*17)/35;
    let gap=muldiv(max(0,abs(i-15)-5),H,48);
    box(x,y-gap-5,w,10,2);box(x,y+gap-1,w,9,2);
    box(x,y-gap-7,w,2,1);box(x,y+gap+7,w,2,1);
    if((phi+i*44)%360<99){box(x,y-gap-3,w,2,3);}
    if((phi+360-i*36)%360<78){box(x,y+gap+4,w,2,4);}
    i++;
  }
}
