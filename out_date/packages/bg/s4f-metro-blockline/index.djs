// bg/s4f-metro-blockline · Metro Blockline · Original geometric score/event visual
const D=#142034;
const M=#4b5b8c;
const A=#8ed9ff;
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
  for(i in 0..7){let x=8+i*26;B(x,12,21,2,M);B(x,51,21,2,M);B(x+2,15,4,5,M);B(x+15,44,4,5,M);}B(7,35,177,2,M);let q=2+V(161);B(8+q,32,8,7,A);B(177-q,50,5,4,A);
}
