// border/s3f-relay-edges · Relay Edges · Original geometric score/event visual
const D=#03060d;
const M=#765eaa;
const A=#e1adff;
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
  B(3,5,186,2,M);B(3,57,186,2,M);let k=V(306);let v=k<155?k:309-k;B(15+v,3,13,4,A);B(161-v,57,13,4,v>79?A:M);B(3,7+v%41,3,9,M);B(186,47-v%41,3,9,A);
}
