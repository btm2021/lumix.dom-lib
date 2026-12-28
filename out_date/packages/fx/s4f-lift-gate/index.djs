// fx/s4f-lift-gate · Lift Gate · Original geometric score/event visual
const D=#2c201a;
const M=#8a593e;
const A=#ffc47c;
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
  B(49,10,4,44,M);B(139,10,4,44,M);B(49,10,94,4,M);let a=V(160)%100;let y=11+(a<50?a:100-a)/2;B(54,y,84,4,A);for(i in 0..8){B(56+i*10,y+4,3,12,M);}B(51,53,90,2,M);
}
