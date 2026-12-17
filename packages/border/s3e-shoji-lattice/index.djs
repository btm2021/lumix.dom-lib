// border/s3e-shoji-lattice 0.1.0 - Edge panels step to open slats while a broad middle stays clear for text.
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
 box(0,0,192,64,#262224); box(0,0,192,3,#795443); box(0,61,192,3,#795443);
 for (i in 0..7) { let y=i*9; let w=4+wave(i*7,14)/2;
   box(1,y+1,16,7,#54463b); box(2,y+2,w,4,#a58e79);
   box(175,y+1,16,7,#54463b); box(190-w,y+2,w,4,#a58e79);
 }
 box(17,4,1,56,#88664f); box(174,4,1,56,#88664f);
 
}
