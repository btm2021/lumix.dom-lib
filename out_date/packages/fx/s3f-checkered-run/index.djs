// fx/s3f-checkered-run · Checkered Run · Original geometric score/event visual
const D=#12212d;
const M=#5b8290;
const A=#f5f8e9;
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
  for(i in 0..5){let x=70+i*11;let k=(V(28)+i*5)%18;let y=17-abs(9-k)/2;for(j in 0..4){B(x,y+j*7,10,7,(i+j)%2==0?A:M);}}B(65,12,3,40,A);let r=V(120);B(34+r,57,12,2,A);
}
