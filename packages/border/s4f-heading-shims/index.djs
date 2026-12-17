// border/s4f-heading-shims · Heading Shims · Original geometric score/event visual
const D=#03060d;
const M=#487583;
const A=#a1e8ef;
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
  B(4,4,184,2,M);B(4,58,184,2,M);let q=V(167);let z=abs(q-83);for(i in 0..4){B(8+z+i*15,3,7,4,i==0?A:M);B(176-z-i*15,57,7,4,i==0?A:M);}B(4,8,2,48,M);B(185,8,2,48,M);
}
