// bg/s4f-violet-tunnel · Violet Tunnel · Original geometric score/event visual
const D=#20192c;
const M=#604878;
const A=#dfadff;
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
  for(i in 0..7){let x=5+i*27;let q=i%3;B(x,7+q*2,2,48-q*4,M);B(x+2,7+q*2,10,2,M);B(x+2,54-q*2,10,2,M);}B(4,12,183,2,M);B(4,49,183,2,M);let q=V(197)%171;B(9+q,13,9,2,A);B(9+q,47,9,2,A);
}
