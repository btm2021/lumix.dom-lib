// fx/s3f-podium-rise · Podium Rise · Original geometric score/event visual
const D=#211b24;
const M=#6a597c;
const A=#f9d78f;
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
  let a=V(177);let q1=clamp(a/2,0,25);let q2=clamp((a-31)/2,0,16);let q3=clamp((a-64)/2,0,12);B(79,50-q1,34,q1+2,M);B(79,50-q1,34,2,A);B(41,50-q2,35,q2+2,M);B(41,50-q2,35,2,A);B(116,50-q3,35,q3+2,M);B(116,50-q3,35,2,A);
}
