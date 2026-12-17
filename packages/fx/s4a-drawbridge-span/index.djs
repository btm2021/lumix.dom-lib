// fx/s4a-drawbridge-span · Two bridge leaves lift from opposite hinges while the crossing light bars wait.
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
let lift=abs(sw(PH*180/1000,27));
let b=lift*lift/22;
let x=94-lift;
bl(12,42,20,15,c2());bl(160,42,20,15,c2());
line(26,43,x,43-b,c3());
line(166,43,192-x,43-b,c3());
line(26,46,x,46-b,c2());
line(166,46,192-x,46-b,c2());
bl(18,39,5,4,lift<4 ? c4() : c1());
bl(169,39,5,4,lift<4 ? c4() : c1());
}
