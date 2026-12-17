// bg/s4f-midnight-rail-bed · Midnight Rail Bed · Original geometric score/event visual
const D=#202032;
const M=#585f78;
const A=#d3d5f3;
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
  B(5,8,181,2,M);B(5,19,181,2,M);B(5,43,181,2,M);B(5,54,181,2,M);for(i in 0..12){B(7+i*15,10,3,9,M);B(9+i*15,45,3,9,M);}let p=V(169);B(11+p,8,9,3,A);B(175-p,54,8,3,A);
}
