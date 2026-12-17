// fx/s4f-pump-reservoir · Pump Reservoir · Original geometric score/event visual
const D=#152d35;
const M=#417f8f;
const A=#8aefe9;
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
  B(65,13,62,2,M);B(65,49,62,2,M);B(65,13,2,36,M);B(125,13,2,36,M);let t=V(92);let q=abs(t-46)/2;B(68,47-q,56,q+2,A);for(i in 0..5){B(36+i*9,31,4,3,M);B(128+i*7,34,4,3,M);}
}
