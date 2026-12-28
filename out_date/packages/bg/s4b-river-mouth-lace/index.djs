// bg/s4b-river-mouth-lace 0.1.0: A rippled silty foam seam branches below a shallow estuary behind a faint slate background.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 11900;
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
  let i=0;
  while(i<34){
    let x=muldiv(i,W,34);let w=muldiv(i+1,W,34)-x;
    let mixv=abs(i-17)*abs(i-17)/25;
    let y=H*3/4+tri(phi+i*41)/47;
    box(x,y-mixv,w,2,2);box(x,y+mixv/2,w,2,1);
    if((phi+i*52)%360<126){box(x,y-mixv-2,w-1,1,4);}
    if((phi+i*45)%360>200){box(x,y+mixv/2+2,w,1,3);}
    i++;
  }
}
