// bg/s4f-vehicle-catenary · Vehicle Catenary · Original geometric score/event visual
const D=#28201a;
const M=#77513c;
const A=#ffc684;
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
  B(6,12,180,2,M);B(6,51,180,2,M);for(i in 0..7){let x=5+i*25;B(x,12,2,16,M);B(x,40,2,13,M);B(x+2,12,7,2,M);B(x-3,51,7,2,M);}let q=V(160);B(12+q,11,9,4,A);B(171-q,50,9,3,A);
}
