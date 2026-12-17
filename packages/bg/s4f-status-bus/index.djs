// bg/s4f-status-bus · Status Bus · Original geometric score/event visual
const D=#112432;
const M=#337393;
const A=#8defff;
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
  for(i in 0..4){let y=8+i*15;B(7,y,178,2,M);for(j in 0..10){let x=9+j*18;B(x,y+2,2,4,M);}}let u=V(211);for(i in 0..4){let q=(u+i*37)%159;B(12+q,7+i*15,7,3,i%2==0?A:M);}
}
