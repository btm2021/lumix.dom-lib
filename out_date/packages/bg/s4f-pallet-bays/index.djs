// bg/s4f-pallet-bays · Pallet Bays · Original geometric score/event visual
const D=#241934;
const M=#634485;
const A=#d99bff;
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
  for(i in 0..8){let x=5+i*24;B(x,8,19,2,M);B(x,18,19,2,M);B(x,8,2,11,M);B(x+17,8,2,11,M);B(x+4,47,15,2,M);B(x+4,56,15,2,M);B(x+4,47,2,10,M);}let q=(V(183)%128)/16;B(8+q*24,11,8,4,A);B(162-q*24,51,8,4,A);
}
