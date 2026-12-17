// border/s3f-scoreboard-lugs · Scoreboard Lugs · Original geometric score/event visual
const D=#03060d;
const M=#4a6ea8;
const A=#98bfff;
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
  B(3,3,20,3,A);B(3,4,3,11,A);B(169,3,20,3,A);B(186,4,3,11,A);B(3,58,20,3,A);B(3,48,3,11,A);B(169,58,20,3,A);B(186,48,3,11,A);B(27,4,138,2,M);B(27,58,138,2,M);let u=V(56);B(54+u,2,15,4,A);B(124-u,58,15,4,A);
}
