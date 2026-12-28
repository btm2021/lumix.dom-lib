// bg/s4f-industrial-minimap · Industrial Minimap · Original geometric score/event visual
const D=#291e26;
const M=#754959;
const A=#ffadbd;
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
  for(i in 0..7){let x=5+i*28;B(x,8,19,13,M);B(x+2,10,15,9,D);B(x+7,45,16,11,M);B(x+9,47,12,7,D);}B(7,32,178,2,M);let q=V(175);B(7+q,59,7,3,A);
}
