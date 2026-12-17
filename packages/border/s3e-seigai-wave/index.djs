// border/s3e-seigai-wave 0.1.0 - Small stacked wave crests run around opposite rails with a dark center.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3072;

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
 box(0,0,192,64,#152333); box(0,11,192,1,#506c91); box(0,52,192,1,#506c91);
 for (i in 0..13) { let x=i*15-phase%15; let tip=(phase/4+i)%9;
   box(x,7,11,1,#43688e); box(x+2,5,7,1,#648caf); box(x+4,3,3,1,tip<3 ? #e2d4a7 : #9cb8cb);
   box(181-x,56,11,1,#43688e); box(183-x,58,7,1,#648caf); box(185-x,60,3,1,#9cb8cb);
 }
 
}
