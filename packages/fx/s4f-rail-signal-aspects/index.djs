// fx/s4f-rail-signal-aspects · Rail Signal Aspects · Original geometric score/event visual
const D=#142739;
const M=#355e78;
const A=#c6ed96;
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
  B(72,12,48,38,M);B(74,14,44,34,D);let p=(V(171)%150)/50;for(i in 0..3){B(78+i*13,25,9,10,i==p?A:M);B(80+i*13,23,5,2,i==p?A:M);}B(91,50,10,7,M);
}
