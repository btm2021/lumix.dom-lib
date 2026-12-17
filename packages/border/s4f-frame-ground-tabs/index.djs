// border/s4f-frame-ground-tabs · Frame Ground Tabs · Original geometric score/event visual
const D=#03060d;
const M=#416d73;
const A=#8ee4d9;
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
  B(4,3,18,4,A);B(4,4,3,12,A);B(170,3,18,4,A);B(185,4,3,12,A);B(4,57,18,4,A);B(4,48,3,12,A);B(170,57,18,4,A);B(185,48,3,12,A);B(26,5,138,2,M);B(26,58,138,2,M);let q=V(123);B(28+q,4,7,3,A);B(155-q,57,8,3,A);
}
