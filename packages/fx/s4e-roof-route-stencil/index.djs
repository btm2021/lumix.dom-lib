// fx/s4e-roof-route-stencil 0.1.0 - A stepped arrow travels in three tile lengths between two fixed station marks.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3464;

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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#182c37); box(26,12,140,2,#6b8896); box(25,48,141,2,#6b8896);
 let x=35+wave(0,94);
 box(x,29,23,4,#75baa9);
 for(i in 0..5) { box(x+19+i*2,22+i*2,3,3,#a7d3ac); box(x+19+i*2,39-i*2,3,3,#a7d3ac); }
 box(22,23,2,18,#ab9195); box(167,23,2,18,#ab9195);
}
