// bg/s4f-streetlight-blocks · Streetlight Blocks · Original geometric score/event visual
const D=#281f17;
const M=#705a43;
const A=#ffdc92;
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
  for(i in 0..8){let x=7+i*24;B(x,7,2,13,M);B(x,7,10,2,M);B(x+7,9,4,4,M);B(x+4,48,8,4,M);B(x+5,54,5,2,M);}let p=(V(187)%128)/16;B(14+p*24,9,4,4,A);B(13+(7-p)*24,54,5,2,A);
}
