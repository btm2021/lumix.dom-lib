// border/s4f-pallet-frame · Pallet Frame · Original geometric score/event visual
const D=#03060d;
const M=#716850;
const A=#f4dfaa;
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
  B(5,4,183,2,M);B(5,58,183,2,M);for(i in 0..7){let x=10+i*24;B(x,6,12,3,M);B(x,55,12,3,M);}let q=V(168);B(11+q,3,8,3,A);B(172-q,58,8,3,A);
}
