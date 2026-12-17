// bg/s4f-dock-skyline · Dock Skyline · Original geometric score/event visual
const D=#171a2b;
const M=#4d456f;
const A=#d4a9f6;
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
  for(i in 0..8){let x=9+i*24;let h=13+(i*11)%16;B(x,53-h,2,h,M);B(x,53-h,13,2,M);B(x+10,55-h,2,8,M);B(x-3,51,8,2,M);}B(5,55,183,2,M);let q=V(171);B(9+q%160,55,9,2,A);B(14+q%154,60,13,2,M);
}
