// border/s4f-guard-rail-chase · Guard Rail Chase · Original geometric score/event visual
const D=#03060d;
const M=#3a6878;
const A=#73e5e6;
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
  B(4,4,184,2,M);B(4,58,184,2,M);B(4,6,2,51,M);B(186,6,2,51,M);let q=V(455)%464;if(q<181){B(4+q,3,8,3,A);}else if(q<231){B(184,5+q-181,4,7,A);}else if(q<412){B(183-(q-231),57,8,3,A);}else{B(3,58-(q-412),4,7,A);}
}
