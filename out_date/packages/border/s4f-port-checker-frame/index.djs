// border/s4f-port-checker-frame · Port Checker Frame · Original geometric score/event visual
const D=#03060d;
const M=#7a6156;
const A=#fff1b2;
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
  for(i in 0..19){let x=7+i*9;let j=(V(205)%190)/10;B(x,3,6,4,i==j?A:(i%2==0?M:D));B(x,57,6,4,18-i==j?A:(i%2==1?M:D));}B(3,8,3,48,M);B(186,8,3,48,M);
}
