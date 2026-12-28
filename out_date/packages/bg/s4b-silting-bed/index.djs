// bg/s4b-silting-bed 0.1.0: Sediment stripes accumulate below a stationary river-bank shadow, then disperse in angled slabs.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 14600;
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
  return i == 0 ? #222235 : i == 1 ? #3f3547 : i == 2 ? #5b4a59 : i == 3 ? #816669 : #b5947c;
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
  clear(#222235);
  let j=0;
  while(j<5){
    let y=muldiv(j+3,H,8);
    let n=6+j*2;
    let i=0;
    while(i<n){
      let x=muldiv(i,W,n);let w=muldiv(i+1,W,n)-x;
      let l=tri(phi+j*44+i*30);
      box(x-i%3,y+l/75,w,max(1,l/37),j<3?1:2);
      if(l>120){box(x,y+l/75,w,1,j==4?4:3);}
      i++;
    }
    j++;
  }
}
