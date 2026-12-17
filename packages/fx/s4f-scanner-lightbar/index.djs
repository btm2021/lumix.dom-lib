// fx/s4f-scanner-lightbar · Scanner Lightbar · Original geometric score/event visual
const D=#122537;
const M=#43749d;
const A=#92e8ff;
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
  for(i in 0..17){let x=27+i*8;let y=16+i%3*3;B(x,y,3+(i%3),31-i%3*4,M);}let q=V(200)%170;B(12+q,14,4,36,A);B(7,12,22,2,M);B(160,53,22,2,M);
}
