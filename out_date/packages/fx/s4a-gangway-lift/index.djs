// fx/s4a-gangway-lift · A gangway lifts through three fixed landing checkpoints and stops at each reversal.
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
function c0(): color { return PAL == 1 ? #081226 : PAL == 2 ? #150d13 : #150d13; }
function c1(): color { return PAL == 1 ? #20395a : PAL == 2 ? #34243b : #34243b; }
function c2(): color { return PAL == 1 ? #426989 : PAL == 2 ? #a05a46 : #a05a46; }
function c3(): color { return PAL == 1 ? #74c6fb : PAL == 2 ? #f4a770 : #f4a770; }
function c4(): color { return PAL == 1 ? #dbf3ff : PAL == 2 ? #fbe3a9 : #fbe3a9; }
export function paint() {
  clear(c0());
let q=abs(sw(PH*180/1000,22));
bl(18,47,14,9,c2());
let j=0;
while(j<7) {
 let x=26+j*21;
 let y=48-q*j/6;
 bl(x,y-1,8,4,c3());
 bl(x+5,y+2,3,5,c2());
 j++;
}
line(24,47,158,47-q,c2());
bl(150,15,28,2,c1());bl(150,34,28,2,c1());bl(150,52,28,2,c1());
}
