// bg/s4f-warehouse-beacons · Warehouse Beacons · Original geometric score/event visual
const D=#242617;
const M=#687345;
const A=#d8ff89;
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
  for(i in 0..8){let x=6+i*24;B(x,11,14,3,M);B(x+3,14,3,4,M);B(x+6,18,3,4,M);B(x+6,50,14,3,M);B(x+3,46,3,4,M);}B(4,55,185,2,M);let q=V(169);B(10+q,10,8,3,A);B(174-q,55,9,2,A);
}
