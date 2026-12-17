// bg/s3f-press-wall · Press Wall · Original geometric score/event visual
const D=#24192a;
const M=#694789;
const A=#d48dfd;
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
  for(i in 0..3){ for(j in 0..8){let x=7+j*23+((i%2)*8);let y=8+i*17;B(x,y,12,2,M);B(x,y+2,2,8,M);B(x+4,y+5,10,2,M);}}let k=V(136);B(22+k,4,12,2,A);B(157-k,59,13,2,A);
}
