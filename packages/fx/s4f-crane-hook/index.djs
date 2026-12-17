// fx/s4f-crane-hook · Crane Hook · Original geometric score/event visual
const D=#24261a;
const M=#73764b;
const A=#eff49d;
let sw=192;
let sh=64;
let tm=0;
let ts=0;
let cy=4800;
export function setup(w: int, h: int, period: time) {
  sw=max(8,w); sh=max(8,h); cy=clamp(int(period),1800,12000); tm=0; ts=0;
}
export function step(dt: time) {
  ts=(ts+clamp(int(dt),0,100))%cy;
  tm=ts/32*32;
}
function V(n: int): int { return muldiv(tm,n,cy); }
function B(x: int,y: int,w: int,h: int,c: color) {
  let a=clamp(x*sw/192,0,sw);
  let b=clamp(y*sh/64,0,sh);
  let e=clamp((x+w)*sw/192,0,sw);
  let f=clamp((y+h)*sh/64,0,sh);
  if(e>a && f>b) { fill(a,b,e-a,f-b,c); }
}
export function paint() {
  clear(D);
  B(33,9,125,3,M);B(36,12,2,37,M);B(154,12,2,37,M);let t=V(127);let v=clamp(t<63?t:126-t,0,63);let x=58+v;let y=25+v/4;B(x,11,9,4,A);B(x+4,15,2,y-11,M);B(x+4,y,2,8,A);B(x+5,y+6,8,2,A);B(x+12,y+2,2,6,A);
}
