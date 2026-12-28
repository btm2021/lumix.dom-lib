// fx/s4f-entry-barrier · Entry Barrier · Original geometric score/event visual
const D=#272318;
const M=#786549;
const A=#ffd787;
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
  B(43,42,23,12,M);B(51,34,8,9,A);let v=V(151);let q=clamp(abs(v-75)/3-3,0,21);for(i in 0..16){B(55+i*6,35-i*q/16,7,3,i%3==0?M:A);}B(28,55,135,2,M);
}
