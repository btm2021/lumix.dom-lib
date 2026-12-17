// bg/s3f-speed-oval · Speed Oval · Original geometric score/event visual
const D=#24182f;
const M=#784b9b;
const A=#db9bff;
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
  for (i in 0..3) {let x=15+i*9;let y=8+i*6;B(x+10,y,152-i*18,2,M);B(x+10,54-i*6,152-i*18,2,M);B(x,y+8,2,32-i*12,M);B(174-i*9,y+8,2,32-i*12,M);B(x+3,y+4,7,2,M);B(166-i*9,y+4,7,2,M);}for (i in 0..3) {let r=(V(165)+i*21)%125;B(31+r,8+i*6,10,2,A);}
}
