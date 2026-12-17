// border/s3f-lane-ticks · Lane Ticks · Original geometric score/event visual
const D=#03060d;
const M=#3d687a;
const A=#7deafb;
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
  B(3,3,186,2,M);B(3,59,186,2,M);B(4,6,2,52,M);B(186,6,2,52,M);for(i in 0..10){let x=8+i*17;B(x,6,8,2,M);B(x,56,8,2,M);}let v=V(147);B(18+v,3,11,4,A);B(163-v,57,11,4,A);
}
