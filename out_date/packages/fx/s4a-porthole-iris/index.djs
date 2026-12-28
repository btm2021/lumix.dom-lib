// fx/s4a-porthole-iris · Eight radial shutters curl outward to a small centered opening.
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
function sw(a: int, b: int): int { return int(sin(fix((a + 720) % 360)) * clamp(b,-1024,1024)); }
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
function c0(): color { return PAL == 1 ? #081226 : PAL == 2 ? #150d13 : #0a0d23; }
function c1(): color { return PAL == 1 ? #20395a : PAL == 2 ? #34243b : #302750; }
function c2(): color { return PAL == 1 ? #426989 : PAL == 2 ? #a05a46 : #664e98; }
function c3(): color { return PAL == 1 ? #74c6fb : PAL == 2 ? #f4a770 : #b18cf2; }
function c4(): color { return PAL == 1 ? #dbf3ff : PAL == 2 ? #fbe3a9 : #f3dcff; }
export function paint() {
  clear(c0());
let q=2+(500-abs(PH-500))*18/500;
let i=0;
while(i<8){
 let a=i*45;
 let x=96+sw(a,q);let y=32+sw(a+90,q*2/3);
 line(x,y,96+sw(a+29,39),32+sw(a+119,25), i%2==0 ? c3() : c2());
 bl(94+sw(a,43),31+sw(a+90,27),4,3,c4());
 i++;
}
bl(92,29,8,6,c1());
}
