// fx/s4f-valve-cycle · Valve Cycle · Original geometric score/event visual
const D=#18291e;
const M=#437556;
const A=#87f8ba;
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
  B(15,29,163,2,M);B(15,40,163,2,M);let u=V(170);let y=5+abs(u%90-45)/2;B(85,28-y/2,23,y/2+3,A);B(85,40,23,y/2+3,A);for(i in 0..5){let q=(u+i*13)%68;B(19+q,34,5,3,i==3?A:M);if(y<16){B(111+q,35,5,2,A);}}
}
