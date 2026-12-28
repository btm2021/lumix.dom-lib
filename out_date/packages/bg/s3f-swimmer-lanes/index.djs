// bg/s3f-swimmer-lanes · Swimmer Lanes · Original geometric score/event visual
const D=#102b43;
const M=#286c97;
const A=#65def5;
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
  for(i in 0..5){let y=9+i*11;for(j in 0..13){B(8+j*14,y,8,2,M);}}for(i in 0..4){let a=(V(198)+i*41)%161;B(12+a,15+i*11,14,2,A);B(9+a,17+i*11,8,2,M);}B(7,10,2,45,M);B(182,10,2,45,M);
}
