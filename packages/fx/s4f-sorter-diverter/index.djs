// fx/s4f-sorter-diverter · Sorter Diverter · Original geometric score/event visual
const D=#2a1d2a;
const M=#7f5477;
const A=#ecafe3;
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
  B(22,30,74,3,M);B(115,19,52,2,M);B(115,45,52,2,M);for(i in 0..5){B(92+i*5,30-i*2,6,2,M);B(92+i*5,33+i*2,6,2,M);}let q=V(171);let x=27+q%127;let y=x<92?28:(q>85?43:17);B(x,y,10,6,A);
}
