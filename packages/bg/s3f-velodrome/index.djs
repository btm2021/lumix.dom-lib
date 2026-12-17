// bg/s3f-velodrome · Velodrome · Original geometric score/event visual
const D=#301b21;
const M=#875345;
const A=#ffc388;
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
  for (i in 0..6){let x=i*35-29;B(x,57,80,2,M);B(x+14,41,80,2,M);B(x+28,25,80,2,M);B(x+42,9,80,2,M);B(x+13,43,2,14,M);B(x+27,27,2,14,M);B(x+41,11,2,14,M);}let a=V(98);B(28+a,9,23,2,A);B(141-a,57,23,2,A);
}
