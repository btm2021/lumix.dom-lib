// fx/s4f-cylinder-stroke · Cylinder Stroke · Original geometric score/event visual
const D=#282137;
const M=#6d538c;
const A=#dcb7ff;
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
  B(32,14,71,3,M);B(32,45,71,3,M);B(32,17,4,28,M);B(100,17,4,28,M);let u=V(143)%120;let q=u<60?u:120-u;B(102,28,17+q,6,A);B(118+q,22,6,18,A);B(46,26,49,10,M);
}
