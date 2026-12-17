// bg/s3e-rattan-grid 0.1.0 - Warp posts alternate in front of slatted rattan as a warm highlight progresses.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3952;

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
 box(0,0,192,64,#25170f);
 for (i in 0..8) { let x=i*24; box(x+2,0,5,64,#755638); box(x+3,0,1,64,#a67941); }
 for (j in 0..8) { let y=j*8; box(0,y+2,192,2,#503222);
   let start=((phase/20+j)%4)*48; box(start,y+2,24,2,#b0844c);
   for (i in 0..4) { let x=i*48+(j%2)*24+2; box(x,y+1,5,4,#916b40); }
 }
 
}
