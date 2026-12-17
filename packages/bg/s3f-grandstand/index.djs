// bg/s3f-grandstand · Grandstand · Original geometric score/event visual
const D=#17223d;
const M=#395a8e;
const A=#88bfff;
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
  for (i in 0..5) {let x=9+i*13;let y=11+i*9;B(x,y,174-i*26,2,M);let s=(i*5+V(16))%13;for (j in 0..11) {if (j<12-i*2) {B(x+3+j*13,y+3,5,3,j==s?A:M);}}}
}
