// bg/s4f-conveyor-tread · Conveyor Tread · Original geometric score/event visual
const D=#102323;
const M=#366d62;
const A=#8dfbd5;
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
  B(4,11,184,2,M);B(4,54,184,2,M);let q=V(149)%18;for(i in 0..12){let x=i*18+q-14;B(x,16,9,2,M);B(x+4,18,7,2,M);B(x+6,44,8,2,M);B(x+3,46,8,2,M);}B(12+V(165),9,6,4,A);
}
