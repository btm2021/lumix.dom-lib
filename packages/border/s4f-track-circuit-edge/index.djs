// border/s4f-track-circuit-edge · Track Circuit Edge · Original geometric score/event visual
const D=#03060d;
const M=#75503b;
const A=#ffc48a;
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
  B(8,4,176,2,M);B(8,58,176,2,M);for(i in 0..8){let y=6+i*7;let p=(V(176)%144)/18;B(3,y,4,4,i==p?A:M);B(185,y,4,4,7-i==p?A:M);}
}
