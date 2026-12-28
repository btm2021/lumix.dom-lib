// fx/s3f-penalty-card · Penalty Card · Original geometric score/event visual
const D=#271a18;
const M=#8a4c27;
const A=#ffb839;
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
  let a=V(187);let p=clamp(a,0,35);let r=clamp(a-87,0,34);B(52+p,19,22,31,M);B(52+p,18,22,2,A);B(119-r,20,19,29,A);B(119-r,48,19,2,M);B(32,26,8,2,M);B(154,38,8,2,M);
}
