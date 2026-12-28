// border/s3e-ceramic-key 0.1.0 - Counter-rotating ceramic Greek-key shapes illuminate separated border tiles.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4050;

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
 box(0,0,192,64,#162a3a);
 for (i in 0..14) { let x=i*14; let q=(i+phase/6)%13;
   box(x,3,13,7,#415978); box(x+2,4,8,1,#9bb1c4); box(x+8,5,2,4,#9bb1c4);
   box(x+5,5,1,3,q<4 ? #e6d9ae : #698eac);
   box(179-x,54,13,7,#445b73); box(181-x,59,8,1,#9bb1c4); box(187-x,55,2,4,#9bb1c4);
 }
 box(3,11,2,42,#546782); box(187,11,2,42,#546782);
 
}
