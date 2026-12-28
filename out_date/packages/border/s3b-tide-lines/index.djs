// border/s3b-tide-lines 0.1.0: Two incised tidelines brighten where a wave reaches each tide mark on an opaque LED rim.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 9200;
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
  return i == 0 ? #162640 : i == 1 ? #23506a : i == 2 ? #328697 : i == 3 ? #6abecc : #c4ece2;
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
  let s=0;
  while(s<4) {
    let L=s%2==0?W:H; let n=clamp(L/14,4,16); let i=0;
    ridge(s,0,1,L,1,1); ridge(s,0,6,L,1,2);
    while(i<n) {
      let a=muldiv(i,L,n);let l=muldiv(i+1,L,n)-a;
      let d=tri(phi+i*57+s*83)/40;
      ridge(s,a+l/2,1,2,5,i%2==0?2:1);
      ridge(s,a+1,1+d,max(1,l-2),2,d>=3?3:1);
      if(d>=4){ridge(s,a+l/2-1,6,4,1,4);}
      i++;
    }
    s++;
  }
}
