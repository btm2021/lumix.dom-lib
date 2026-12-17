// fx/s3e-market-scale 0.1.1 - A mechanical market scale shifts bars and rings around a weight indicator.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3780;

export function setup(w: int,h: int,period: int) {
  planeW=max(1,w); planeH=max(1,h);
  exact=w==192 && h==64;
  cycle=clamp(period,1800,10000);
  elapsed=0; phase=0;
}
export function step(dt: time) {
  elapsed=(elapsed+clamp(int(dt),0,100))%cycle;
  phase=muldiv(elapsed,128,cycle);
}
function wave(offset: int,amplitude: int): int {
  return muldiv(64-abs((phase+offset)%128-64),amplitude,64);
}
// Normalize to the allocated canvas and let fill clip at its edge.
function box(x: int,y: int,w: int,h: int,c: color) {
  if (exact) { fill(x,y,w,h,c); return; }
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#172830); box(46,13,100,4,#aba37b); box(58,17,76,2,#776d56);
 box(80,20,32,32,#698480); box(85,24,22,24,#203940);
 let q=wave(0,16);
 box(95,34,2,2,#f1cb83);
 for (i in 0..9) { box(96+((q-8)*i)/9,35-i,1,2,#f1cb83); }
 box(62,52,68,4,#8c8875);
 box(66+q/2,7,46-q/2,6,#bd7e54); box(70+q/2,6,31-q/2,2,#e9ac67);
 
}
