// border/s4f-buffer-bracket · Buffer Bracket · Original geometric score/event visual
const D=#03060d;
const M=#756349;
const A=#ffdb8f;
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
  B(7,3,178,2,M);B(7,59,178,2,M);for(i in 0..7){let y=8+i*7;B(3,y,5,2,M);B(184,y,5,2,M);}let p=V(57)%50;B(5,5+p,3,5,A);B(184,55-p,3,5,A);B(13,6,13,2,M);B(164,56,13,2,M);
}
