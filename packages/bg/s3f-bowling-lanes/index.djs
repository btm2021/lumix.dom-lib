// bg/s3f-bowling-lanes · Bowling Lanes · Original geometric score/event visual
const D=#2d2015;
const M=#795538;
const A=#ffca80;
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
  for(i in 0..10){let x=22+i*16;B(x,13,2,38,M);B(x-2,50,6,3,M);B(44+i*11,7,3,3,M);}for(i in 0..5){B(35+i*25,32,5,2,M);B(37+i*25,29,2,3,M);}let a=V(27);B(34,19+a,3,9,A);B(154,46-a,3,9,A);
}
