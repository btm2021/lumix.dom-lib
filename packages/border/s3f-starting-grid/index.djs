// border/s3f-starting-grid · Starting Grid · Original geometric score/event visual
const D=#03060d;
const M=#465c79;
const A=#84ffaf;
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
  for(i in 0..12){let x=8+i*15;B(x,3,6,3,M);B(x+2,57,6,3,M);if((V(187)%12)==i){B(x,2,6,5,A);B(x+2,56,6,5,A);}}B(3,10,2,19,M);B(3,35,2,19,M);B(187,10,2,19,M);B(187,35,2,19,M);
}
