// fx/s3f-relay-baton · Relay Baton · Original geometric score/event visual
const D=#231935;
const M=#7852a9;
const A=#ddb4ff;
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
  B(24,24,144,2,M);B(24,42,144,2,M);for(i in 0..5){B(77+i*7,31,3,4,M);}let a=V(157);let v=a<78?a:156-a;B(26+v,24,16,3,A);B(149-v,39,16,3,a>78?A:M);B(86,15,19,2,M);B(86,51,19,2,M);
}
