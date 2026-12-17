// bg/s3f-tournament-tree · Tournament Tree · Original geometric score/event visual
const D=#252040;
const M=#55558e;
const A=#a8b5ff;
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
  for(i in 0..4){let y=10+i*14;B(6,y,29,2,M);B(157,y,29,2,M);}B(34,10,2,43,M);B(156,10,2,43,M);B(35,24,26,2,M);B(35,39,26,2,M);B(131,24,26,2,M);B(131,39,26,2,M);B(59,24,2,17,M);B(131,24,2,17,M);B(60,31,73,2,M);let a=V(58);B(9+a,10,6,2,A);B(177-a,53,6,2,A);
}
