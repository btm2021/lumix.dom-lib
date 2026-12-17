// border/s4f-manual-override-rim · Manual Override Rim · Original geometric score/event visual
const D=#03060d;
const M=#5d7a5a;
const A=#c7ff9f;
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
  for(i in 0..5){let j=(V(169)%150)/30;B(8+i*36,3,26,2,i==j?A:M);B(8+i*36,59,26,2,4-i==j?A:M);}B(4,8,2,9,M);B(4,47,2,9,M);B(186,8,2,9,M);B(186,47,2,9,M);
}
