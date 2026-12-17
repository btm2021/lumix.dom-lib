// fx/s3f-finish-gate · Finish Gate · Original geometric score/event visual
const D=#171f32;
const M=#4567ad;
const A=#93beff;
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
  B(39,21,5,31,M);B(148,21,5,31,M);B(36,17,120,4,M);B(34,51,16,3,A);B(142,51,16,3,A);let r=V(190)%108;B(41+r,17,8,4,A);for(i in 0..6){B(61+i*12,44,6,2,M);}B(25+V(131),47,11,3,A);
}
