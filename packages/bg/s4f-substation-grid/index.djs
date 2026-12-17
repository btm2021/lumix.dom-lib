// bg/s4f-substation-grid · Substation Grid · Original geometric score/event visual
const D=#101f22;
const M=#335a55;
const A=#8ef2b7;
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
  for(i in 0..9){let x=7+i*22;B(x,8,2,49,M);B(x+3,10,5,2,M);B(x+3,54,5,2,M);}for(i in 0..3){B(5,14+i*17,182,2,M);}let q=(V(233)%144)/18;B(10+q*22,12,5,6,A);B(171-q*22,47,5,6,A);
}
