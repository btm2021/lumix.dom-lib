// fx/s4f-arm-jog · Arm Jog · Original geometric score/event visual
const D=#252134;
const M=#7a6d9c;
const A=#e8ceff;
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
  B(69,53,43,3,M);B(86,45,8,8,M);let q=V(79);let t=clamp(abs(q-39),0,39);for(i in 0..6){B(88+i*(t-19)/9,43-i*4,5,5,M);}let p=94+(t-19)*5/9;B(p,19,21,4,A);B(p+20,17,3,11,A);B(p+25,16,7,2,M);B(p+25,26,7,2,M);
}
