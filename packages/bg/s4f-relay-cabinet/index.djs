// bg/s4f-relay-cabinet · Relay Cabinet · Original geometric score/event visual
const D=#14293c;
const M=#3e6390;
const A=#93caff;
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
  for(i in 0..6){let x=8+i*32;B(x,7,22,16,M);B(x+2,9,18,12,D);B(x+4,14,4,4,M);B(x+13,14,4,4,M);B(x+4,49,14,2,M);B(x+6,52,10,2,M);}let q=(V(168)%132)/22;B(12+q*32,10,13,2,A);B(173-q*32,53,8,2,A);
}
