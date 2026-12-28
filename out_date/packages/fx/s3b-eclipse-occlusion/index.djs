// fx/s3b-eclipse-occlusion 0.1.0: A dark moon physically occludes a timed sun disk, exposing a ring and drifting prominence on an opaque canvas.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12300;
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
  return i == 0 ? #081125 : i == 1 ? #482039 : i == 2 ? #b75d39 : i == 3 ? #dc8d4e : #f0ca73;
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


function disk(x: int, y: int, r: int, c: int) {
  let j = -r;
  while (j <= r) {
    let h = max(0, r - muldiv(j,j,max(1,r)));
    box(x-h,y+j,2*h+1,1,c);
    j++;
  }
}

export function paint() {
  clear(#081125);
  let x=W/2;let y=H/2;let r=clamp(H/3,4,22);
  let dx=muldiv(phi,4*r,360)-2*r;
  disk(x,y,r+2,1);disk(x,y,r,2);
  disk(x,y,r-2,3);
  box(x-r/2,y-r/2,r,1,4);
  disk(x+dx,y-r/8,r-1,0);
  if(abs(dx)<r/3){box(x+r-1,y-r/3,3,3,4);}
}
