// fx/s4f-braking-ramp · Braking Ramp · Original geometric score/event visual
const D=#281b22;
const M=#815265;
const A=#ffb0c0;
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
  B(19,43,154,3,M);for(i in 0..9){B(109+i*7,46,2,5,M);}let v=V(200);let q=v<96?v:96;let a=clamp((183-v)*q/100,0,125);B(30+a,31,17,10,A);B(27+a,38,4,3,M);B(34+a,42,9,2,M);B(156,19,4,29,M);
}
