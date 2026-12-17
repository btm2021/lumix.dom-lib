// border/s3f-playoff-bracket · Playoff Bracket · Original geometric score/event visual
const D=#03060d;
const M=#825d8c;
const A=#f4b7e7;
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
  for(i in 0..8){let x=9+i*23;let c=(V(223)%8)==i?A:M;B(x,3,8,2,c);B(x+7,4,2,5,c);B(x+8,7,8,2,c);B(x,58,8,2,c);B(x+7,54,2,5,c);B(x+8,53,8,2,c);}B(3,13,2,38,M);B(187,13,2,38,M);
}
