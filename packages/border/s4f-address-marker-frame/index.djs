// border/s4f-address-marker-frame · Address Marker Frame · Original geometric score/event visual
const D=#03060d;
const M=#526d90;
const A=#aed8ff;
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
  for(i in 0..7){let x=10+i*24;let s=((V(167)%112)/16)==i?A:M;B(x,3,10,2,s);B(x,6,3,2,M);B(x+7,6,3,2,M);B(x,58,10,2,s);B(x,55,3,2,M);B(x+7,55,3,2,M);}B(4,10,2,44,M);B(186,10,2,44,M);
}
