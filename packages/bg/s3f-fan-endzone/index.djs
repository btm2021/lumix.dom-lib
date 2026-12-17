// bg/s3f-fan-endzone · Fan Endzone · Original geometric score/event visual
const D=#291525;
const M=#7a3653;
const A=#ff91bb;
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
  for(i in 0..13){let x=6+i*14;let k=(i*23+V(270))%110;let u=8-abs(k-55)/9;B(x,8,6,7+u,M);B(x+3,48-u,6,8+u,M);B(x,17+u,4,2,k<8?A:M);B(x+5,45-u,4,2,k>102?A:M);}B(4,28,184,2,M);B(4,34,184,2,M);
}
