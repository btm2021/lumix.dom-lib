// bg/s3f-rugby-lines · Rugby Lines · Original geometric score/event visual
const D=#133022;
const M=#447648;
const A=#a7df69;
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
  B(6,8,180,2,M);B(6,55,180,2,M);B(7,8,2,47,M);B(183,8,2,47,M);for(i in 0..7){let x=14+i*27;B(x,10,2,45,M);for(j in 0..4){B(x+4,13+j*12,6,2,M);}}B(91,29,10,2,M);B(95,21,2,19,M);let a=V(39);B(11,12+a,9,2,A);B(173,51-a,9,2,A);
}
