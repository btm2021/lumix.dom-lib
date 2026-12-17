// fx/s4f-relay-contact · Relay Contact · Original geometric score/event visual
const D=#15223b;
const M=#49638f;
const A=#9fceff;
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
  B(30,35,39,3,M);B(123,35,39,3,M);B(65,33,7,6,A);B(121,33,7,6,A);let q=V(160);let t=clamp(q<80?q:160-q,0,80);for(i in 0..9){B(70+i*5,34-i*(11-t/8)/9,7,3,i<7?M:A);}
}
