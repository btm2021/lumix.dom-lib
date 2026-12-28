// fx/s3b-lotus-basin 0.1.0: A centre lotus opens overlapping eight-pixel petals above a slowly spreading asymmetric reflection.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 11400;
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
  return i == 0 ? #182331 : i == 1 ? #335260 : i == 2 ? #594362 : i == 3 ? #ae6d86 : #ebac9e;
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
  clear(#182331);
  let x=W/2;let y=H/2-H/14;let rad=5+tri(phi)/18;
  let i=0;
  while(i<8){
    let a=i*45;
    let p=x+int(cos(fix(a))*rad);
    let q=y+int(sin(fix(a))*(rad/2));
    let h=3+rad/3;
    box(p-5,q-h/2,10,h,2);
    box(p-4,q-h/2,8,2,3);
    box(p-2,q-h/2+1,4,2,i%2==0?4:3);
    i++;
  }
  box(x-3,y-2,6,5,4);
  i=0;
  while(i<6){
    let span=6+tri(phi+55*i)/10;
    box(x+int(sin(fix(phi))*4)-span,H*3/4+i*2,span*2,1,i%2==0?2:1);
    i++;
  }
}
