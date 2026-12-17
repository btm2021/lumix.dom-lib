// border/s3f-finish-chicane · Finish Chicane · Original geometric score/event visual
const D=#03060d;
const M=#877352;
const A=#fff4b7;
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
  for(i in 0..5){let a=4+i*5;let c=(V(190)%5)==i?A:M;B(a,3+i%2*3,4,3,c);B(187-a,3+i%2*3,4,3,c);B(a,56+i%2*3,4,3,c);B(187-a,56+i%2*3,4,3,c);}B(34,4,124,2,M);B(34,58,124,2,M);B(34+V(112),4,8,2,A);
}
