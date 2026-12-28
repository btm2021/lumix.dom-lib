// bg/s4e-wire-step-avenue 0.1.0 - Printed conductors climb staggered levels; a pulse moves through stepped turns.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4624;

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
 box(0,0,192,64,#162829);
 for(i in 0..8) {
  let x=4+i*24; let h=7+i%3*6; let tail=4+wave(i*17,16);
  box(x,h,16,1,#4b7164); box(x+15,h,1,10,#4b7164); box(x+15,h+9,11,1,#55756b);
  box(x,57-h,17,1,#876c4b); box(x+16,48-h,1,10,#876c4b);
  box(x+tail,h,3,1,#badea1); box(x+1,56-h,3,3,#b78d62);
 }
}
