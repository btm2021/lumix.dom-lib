// fx/s4a-rope-pulley · Two pulley wheels trade a moving belt whose markers show the direction of tension.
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
function c0(): color { return PAL == 1 ? #081226 : PAL == 2 ? #150d13 : #19100a; }
function c1(): color { return PAL == 1 ? #20395a : PAL == 2 ? #34243b : #392c1f; }
function c2(): color { return PAL == 1 ? #426989 : PAL == 2 ? #a05a46 : #a1873c; }
function c3(): color { return PAL == 1 ? #74c6fb : PAL == 2 ? #f4a770 : #f5c85f; }
function c4(): color { return PAL == 1 ? #dbf3ff : PAL == 2 ? #fbe3a9 : #fff0bc; }
export function paint() {
  clear(c0());
let i=0;
while(i<2) {
 let j=0;
 let x=48+96*i;
 while(j<12) {
  let a=j*30+PH*360/1000*(i%2==0 ? 1 : -1);
  bl(x+sw(a,16),30+sw(a+90,16),3,3,c2());
  j++;
 }
 bl(x-2,28,5,5,c4());
 i++;
}
bl(46,14,102,2,c3());bl(46,45,102,2,c3());
let x0=47+(PH*97/1000);
bl(x0,13,7,3,c4());bl(192-x0,44,7,3,c4());
}
