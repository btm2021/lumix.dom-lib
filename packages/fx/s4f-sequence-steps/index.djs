// fx/s4f-sequence-steps · Sequence Steps · Original geometric score/event visual
const D=#182a32;
const M=#477783;
const A=#83e4eb;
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
  for(i in 0..8){let x=32+i*16;let y=17+(i%3)*9;let d=(V(173)%160)/20;B(x,y,11,9,i==d?A:M);B(x+2,y+2,7,5,D);B(x+6,48,2,4,M);}B(27,52,138,2,M);
}
