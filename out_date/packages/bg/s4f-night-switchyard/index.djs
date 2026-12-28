// bg/s4f-night-switchyard · Night Switchyard · Original geometric score/event visual
const D=#0b1926;
const M=#285064;
const A=#70dee9;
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
  B(5,13,182,2,M);B(5,51,182,2,M);for(i in 0..10){let x=12+i*18;B(x,16,3,5,M);B(x,45,3,5,M);if(i>4){B(x,38,3,8,M);}}B(96,37,88,2,M);for(i in 0..7){B(66+i*5,16+i*3,6,2,M);}let q=V(175);B(8+q%160,12,12,4,A);B(180-q%160,50,8,3,A);
}
