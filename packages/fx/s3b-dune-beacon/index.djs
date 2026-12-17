// fx/s3b-dune-beacon 0.1.0: Three narrow mountain-top beacons take turns revealing the relief of a compact silhouette.
let W = 192;
let H = 64;
let age = 0;
let phi = 0;
let cycle = 12200;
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
  return i == 0 ? #151e32 : i == 1 ? #364258 : i == 2 ? #60565b : i == 3 ? #a1846a : #d1ad72;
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
  clear(#151e32);
  let i=0;
  while(i<32){
    let x=muldiv(i,W,32);let w=muldiv(i+1,W,32)-x;
    let d=max(0,6-abs(i-6))+max(0,7-abs(i-17))+max(0,5-abs(i-26));
    let y=H*3/4-d*3;
    box(x,y,w,H-y,1);
    let dist=abs((phi+360-i*12)%360-180);
    let shade=dist<49?4:dist<92?3:2;
    box(x,y,w,2,shade);
    if(dist<52){box(x,y-2,w,1,3);}
    i++;
  }
  let j=0;
  while(j<3){
    let x=muldiv(6+10*j,W,32);let a=(phi+j*120)%360;
    let h=tri(a)/23;
    box(x-2,H/2-6,4,4,4);
    if(a<169){box(x-5,H/2-7-h,10,2,2);box(x-3,H/2-5-h,6,2,3);}
    j++;
  }
}
