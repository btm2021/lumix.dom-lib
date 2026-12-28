// border/s4f-platform-safety · Platform Safety · Original geometric score/event visual
const D=#03060d;
const M=#866732;
const A=#ffe18b;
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
  for(i in 0..16){let x=10+i*11;let c=(V(227)%144)/9==i?A:M;B(x,2,7,3,c);B(x+2,5,6,2,M);B(x,59,7,3,c);B(x+2,57,6,2,M);}B(4,8,2,47,M);B(186,8,2,47,M);
}
