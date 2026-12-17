// border/s4e-underpass-arches 0.1.0 - Shallow underpass arches have distinct offset keystones and closed corner posts.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=5112;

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
 box(0,0,192,64,#222534); box(2,4,2,56,#7a6a85); box(188,4,2,56,#7a6a85);
 for(i in 0..10) {
  let x=i*20-5; let gap=wave(i*16,4);
  for(j in 0..4) {
   let y=6-abs(j-2); box(x+j*4,y+gap,3,1,#936e83); box(189-x-j*4,59-y+gap,3,1,#8e718d);
  }
  box(x+8,3+gap,4,1,#c3a4a1);
 }
}
