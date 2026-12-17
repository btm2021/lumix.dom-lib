// bg/s4f-night-port-gantry · Night Port Gantry · Original geometric score/event visual
const D=#22214a;
const M=#545e91;
const A=#a6c3ff;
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
  B(9,7,173,2,M);B(9,56,173,2,M);for(i in 0..5){let x=11+i*42;B(x,7,3,51,M);B(x+2,11,27,2,M);B(x+24,12,3,13,M);B(x+20,24,10,2,M);}let q=V(31);B(56,14+abs(q-15),8,3,A);B(142,34-abs(q-15),8,3,A);
}
