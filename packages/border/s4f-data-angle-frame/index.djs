// border/s4f-data-angle-frame · Data Angle Frame · Original geometric score/event visual
const D=#03060d;
const M=#615fa0;
const A=#c9baff;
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
  for(i in 0..11){let x=6+i*16;let y=3+(i%2)*2;let t=(V(179)%165)/15;B(x,y,6,2,i==t?A:M);B(x+5,y+2,4,2,M);B(x,61-y,6,2,10-i==t?A:M);B(x+5,59-y,4,2,M);}
}
