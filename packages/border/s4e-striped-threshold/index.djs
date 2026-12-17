// border/s4e-striped-threshold 0.1.0 - Reflective slanted strips drift in opposite directions above and below a pedestrian sign.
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
 box(0,0,192,64,#2a2b37); box(0,0,192,11,#514851); box(0,53,192,11,#514851);
 for(i in 0..12) {
  let x=i*17+phase%17-9;
  for(j in 0..3) { box(x+j*2,j*3,8,2,#b59771); box(184-x-j*2,61-j*3,8,2,#b38972); }
 }
 box(0,12,192,1,#817779); box(0,51,192,1,#817779);
}
