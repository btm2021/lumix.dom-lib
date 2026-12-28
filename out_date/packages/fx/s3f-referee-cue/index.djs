// fx/s3f-referee-cue · Referee Cue · Original geometric score/event visual
const D=#24201c;
const M=#af7946;
const A=#ffd874;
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
  B(63,26,32,11,M);B(60,29,5,5,M);B(90,21,18,16,M);B(100,25,8,4,A);B(104,34,4,3,A);let a=V(205)%48;for(i in 0..3){let q=(a+i*12)%50;B(113+q,28+(i-1)*7,7,3,i==1?A:M);}B(12,18,21,2,M);B(158,47,21,2,M);
}
