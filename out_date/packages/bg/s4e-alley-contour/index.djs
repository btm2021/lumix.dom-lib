// bg/s4e-alley-contour 0.1.0 - Small offset plan-view contours light from an uneven neighborhood pulse.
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
 box(0,0,192,64,#242c39);
 for (i in 0..12) {
  let x=4+i*16; let y=5+i%3*4; let lim=wave(i*19,9);
  box(x,y,13,1,#66728a); box(x+11,y,2,14,#545c73); box(x+2,y+13+lim,10,1,#596e7c);
  box(x,55-y,13,2,#66506a); box(x+3,52-y-lim,2,9,#765c73);
  box(x+6,y+3+lim/2,3,2,#bc9c90);
 }
}
