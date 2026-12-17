// border/s3e-bamboo-join 0.1.0 - Four bamboo rails progress through a cycle of brightened node joints.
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
 box(0,0,192,64,#1c2a24);
 box(2,3,188,4,#4f7045); box(2,57,188,4,#4f7045);
 box(3,7,4,50,#55744c); box(185,7,4,50,#55744c);
 for (i in 0..10) { let x=4+i*19; let n=(phase/5+i*3)%20;
   box(x,2,2,6,n<7 ? #b8c882 : #779361); box(186-x,56,2,6,#8ca66b);
 }
 for (j in 0..4) { let y=10+j*13; box(2,y,6,2,#90b371); box(184,y,6,2,#90b371); }
 
}
