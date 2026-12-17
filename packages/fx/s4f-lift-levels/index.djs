// fx/s4f-lift-levels · Lift Levels · Original geometric score/event visual
const D=#182440;
const M=#5266a2;
const A=#a8c7ff;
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
  B(82,8,2,44,M);B(110,8,2,44,M);for(i in 0..5){B(58,13+i*8,19,2,M);B(116,13+i*8,19,2,M);}let v=V(135);let q=abs(v-67)/2;B(85,10+q,24,8,A);B(87,12+q,20,4,D);
}
