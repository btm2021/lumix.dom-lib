// border/s3f-ring-ropes · Ring Ropes · Original geometric score/event visual
const D=#03060d;
const M=#76508e;
const A=#e5a3ff;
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
  for(i in 0..3){B(5+i*2,4,1,56,i==1?A:M);B(186-i*2,4,1,56,i==1?A:M);}B(10,5,172,2,M);B(10,57,172,2,M);let q=V(92);B(15+q,5,8,3,A);B(170-q,56,8,3,A);B(3,6,6,3,A);B(183,55,6,3,A);
}
