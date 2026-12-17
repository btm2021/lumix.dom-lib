// fx/s3f-aerial-wipe · Aerial Wipe · Original geometric score/event visual
const D=#1a203a;
const M=#5758a6;
const A=#c2c6ff;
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
  let a=V(227);let b=a<90?a:180-a;for(i in 0..7){let u=clamp(b-i*6,0,68);let x=36+i*15;let y=47-i*5;B(x,y-u/4,8,u/4+2,i%2==0?A:M);}B(41,54,109,2,M);B(41,52,4,4,A);B(146,52,4,4,A);
}
