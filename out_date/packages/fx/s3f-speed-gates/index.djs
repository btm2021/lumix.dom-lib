// fx/s3f-speed-gates · Speed Gates · Original geometric score/event visual
const D=#142633;
const M=#326979;
const A=#7feafd;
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
  let s=(V(215)%85)/17;for(i in 0..5){let x=32+i*28;let y=14+i*4;let c=i==s?A:M;B(x,y,19,2,c);B(x,y,2,27-i*4,c);B(x+17,y,2,27-i*4,c);B(x+4,49,11,2,M);}
}
