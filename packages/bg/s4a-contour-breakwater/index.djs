// bg/s4a-contour-breakwater · Staggered seawall blocks use a moving shallow highlight and fixed stepped shadows.
let W = 192;
let H = 64;
let E = 0;
let PH = 0;
let DT = 8000;
let PAL = 0;
export function setup(w: int, h: int, palettev: int, ms: time) {
  W = max(16,w);
  H = max(16,h);
  DT = clamp(int(ms),4000,12000);
  PAL = clamp(palettev,0,2);
  E = 0;
  PH = 0;
}
export function step(dt: time) {
  E = (E + clamp(int(dt),0,100)) % DT;
  PH = muldiv(E / 40,40000,DT);
}
function xx(a: int): int { return muldiv(W,a,192); }
function yy(a: int): int { return muldiv(H,a,64); }
function sw(a: int, b: int): int { return int(sin(fix((a + 720) % 360)) * b); }
function bl(x: int, y: int, w: int, h: int, a: color) {
  let u = xx(x);
  let v = yy(y);
  fill(u,v,max(1,xx(x+w)-u),max(1,yy(y+h)-v),a);
}
function line(x: int, y: int, tx: int, ty: int, a: color) {
  let n = 0;
  while (n <= 16) {
    bl(x + (tx-x)*n/16,y + (ty-y)*n/16,3,2,a);
    n++;
  }
}
function c0(): color { return PAL == 1 ? #081226 : PAL == 2 ? #150d13 : #081226; }
function c1(): color { return PAL == 1 ? #20395a : PAL == 2 ? #34243b : #20395a; }
function c2(): color { return PAL == 1 ? #426989 : PAL == 2 ? #a05a46 : #426989; }
function c3(): color { return PAL == 1 ? #74c6fb : PAL == 2 ? #f4a770 : #74c6fb; }
function c4(): color { return PAL == 1 ? #dbf3ff : PAL == 2 ? #fbe3a9 : #dbf3ff; }
export function paint() {
  clear(c0());
let i=0;
while(i<12) {
  let x=i*16;
  let y=38+(i*7%13);
  bl(x,y,15,64-y,c1());
  bl(x+2,y-2,12,2,c2());
  bl(x+3,y+6,4,13,c0());
  if((i+PH/110)%5==0) { bl(x+4,y+2,9,3,c2()); }
  i++;
}
let u=PH*8/1000;
bl(0,26+u,192,1,c1());
bl(0,30+u,192,1,c1());
}
