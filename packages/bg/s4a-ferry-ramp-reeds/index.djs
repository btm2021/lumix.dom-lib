// bg/s4a-ferry-ramp-reeds · A perspective service ramp leaves two quiet reed silhouettes resettling in opposite directions.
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
function c0(): color { return PAL == 1 ? #081226 : PAL == 2 ? #150d13 : #051812; }
function c1(): color { return PAL == 1 ? #20395a : PAL == 2 ? #34243b : #133631; }
function c2(): color { return PAL == 1 ? #426989 : PAL == 2 ? #a05a46 : #498c6a; }
function c3(): color { return PAL == 1 ? #74c6fb : PAL == 2 ? #f4a770 : #78dfb5; }
function c4(): color { return PAL == 1 ? #dbf3ff : PAL == 2 ? #fbe3a9 : #dcffcc; }
export function paint() {
  clear(c0());
line(2,57,86,28,c2());
line(186,57,105,28,c2());
let i=0;
while(i<8) {
  let x=(i%4)*11 + (i<4 ? 3 : 149);
  let v=sw(PH*360/1000+i*27,8);
  line(x,62,x+v,37+i%4*2,c1());
  bl(48+i*12,47+i%2*4,7,2,c1());
  i++;
}
bl(84,26,23,2,c2());
}
