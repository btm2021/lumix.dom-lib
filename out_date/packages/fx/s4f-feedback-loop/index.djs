// fx/s4f-feedback-loop · Feedback Loop · Original geometric score/event visual
const D=#1c2235;
const M=#525f92;
const A=#b0c6ff;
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
  B(43,14,107,2,M);B(43,47,107,2,M);B(43,16,2,31,M);B(148,16,2,31,M);let u=V(275);let v=u%272;if(v<104){B(44+v,13,7,4,A);}else if(v<136){B(146,14+v-104,5,5,A);}else if(v<240){B(148-(v-136),46,7,4,A);}else{B(41,47-(v-240),5,5,A);}B(80,26,33,3,M);
}
