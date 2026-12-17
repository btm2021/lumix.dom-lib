// border/s3f-timer-strip · Timer Strip · Original geometric score/event visual
const D=#03060d;
const M=#37767b;
const A=#68e0d3;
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
  for(i in 0..15){let x=8+i*12;B(x,4,7,2,M);B(x,58,7,2,M);}let t=V(161);B(10,3,t,3,A);B(182-t,57,t,3,M);B(6,10,2,10,M);B(184,44,2,10,M);
}
