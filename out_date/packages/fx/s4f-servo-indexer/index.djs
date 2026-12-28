// fx/s4f-servo-indexer · Servo Indexer · Original geometric score/event visual
const D=#1b2331;
const M=#64718c;
const A=#cbdbf2;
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
  B(78,12,36,3,M);B(78,49,36,3,M);B(75,15,3,34,M);B(114,15,3,34,M);B(93,29,6,6,A);let a=fix(V(360));for(i in 0..6){let u=int(cos(a)*2*i);let v=int(sin(a)*2*i);B(96+u,32+v,3,3,i==5?A:M);}
}
