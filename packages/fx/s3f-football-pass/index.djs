// fx/s3f-football-pass · Football Pass · Original geometric score/event visual
const D=#132a24;
const M=#438a68;
const A=#d8ffac;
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
  for(i in 0..9){let u=i-4;B(29+i*15,18+u*u,3,2,M);}let i=V(161)%134;let u=i/15-4;B(29+i,17+u*u,7,5,A);B(31+i,19+u*u,3,2,M);B(24,42,13,3,M);B(157,38,13,3,M);
}
