// bg/s4f-receipt-watermark · Receipt Watermark · Original geometric score/event visual
const D=#18303a;
const M=#407e86;
const A=#82e7e8;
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
  for(i in 0..5){let y=6+i*12;B(9,y,24,2,M);B(151,y,30,2,M);for(j in 0..9){if((i+j)%3!=0){B(40+j*12,y,6,2,M);}}}let q=V(101);B(5,9+q%45,3,9,A);B(184,46-q%45,3,9,A);
}
