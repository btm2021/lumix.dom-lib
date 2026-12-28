// border/s4f-sleeper-edge · Sleeper Edge · Original geometric score/event visual
const D=#03060d;
const M=#5e67a1;
const A=#bec8ff;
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
  B(4,2,184,2,M);B(4,7,184,2,M);B(4,55,184,2,M);B(4,60,184,2,M);for(i in 0..16){let x=7+i*11;B(x,4,2,3,M);B(x,57,2,3,M);}let p=V(171);B(8+p,2,9,4,A);B(179-p,58,7,4,A);
}
