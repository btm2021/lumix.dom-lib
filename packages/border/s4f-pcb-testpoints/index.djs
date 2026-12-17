// border/s4f-pcb-testpoints · PCB Testpoints · Original geometric score/event visual
const D=#03060d;
const M=#4c7b59;
const A=#a9ffba;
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
  for(i in 0..16){let x=6+i*11;B(x,4,5,4,M);B(x,57,5,4,M);}let q=(V(198)%160)/10;B(6+q*11,4,5,4,A);B(6+(15-q)*11,57,5,4,A);B(3,10,2,42,M);B(187,10,2,42,M);
}
