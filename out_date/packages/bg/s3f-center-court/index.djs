// bg/s3f-center-court · Center Court · Original geometric score/event visual
const D=#123d31;
const M=#2d9069;
const A=#70ddb2;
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
  B(10,9,172,2,M);B(10,52,172,2,M);B(10,9,2,44,M);B(180,9,2,44,M);B(95,9,2,44,M);B(10,21,28,2,M);B(10,40,28,2,M);B(36,21,2,21,M);B(154,21,28,2,M);B(154,40,28,2,M);B(154,21,2,21,M);for (i in 0..7) {let z = i-3;B(87+abs(z*z)/2,21+i*3,2,3,M);B(103-abs(z*z)/2,21+i*3,2,3,M);}let k=V(126);B(22+k,11,12,2,A);B(158-k,50,12,2,A);
}
