// border/s4e-split-flap-frame 0.1.0 - Split index shutters ring the sign and tilt along three banks of quiet color.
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
 box(0,0,192,64,#272d37);
 for(i in 0..16) {
  let x=i*12; let gap=wave(i*13,5);
  box(x+1,1,10,8,#656979); box(x+2,2,8,5-gap/2,#94949a); box(x+1,6,10,1,#393c4b);
  box(x+1,54,10,9,#605f71); box(x+2,60-gap/2,8,1+gap/3,#a29aa3);
 }
}
