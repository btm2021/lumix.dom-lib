// fx/s3f-shot-tracer · Shot Tracer · Original geometric score/event visual
const D=#2b1e15;
const M=#94633b;
const A=#ffc078;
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
  B(149,28,4,24,M);B(131,30,19,3,A);B(137,36,2,11,M);B(143,37,2,11,M);let a=V(205)%105;let q=(a-52)/9;for(i in 0..5){let z=clamp(a-i*9,0,104);let v=(z-52)/9;B(30+z,16+v*v,4,3,i==0?A:M);}B(140,45,8,2,M);
}
