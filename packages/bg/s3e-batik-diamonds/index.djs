// bg/s3e-batik-diamonds 0.1.0 - Interleaved wax-resist diamonds progress through block-printed indigo panels.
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
 box(0,0,192,64,#182447);
 for (j in 0..4) { for (i in 0..6) {
   let x=i*32+16*(j%2)+6; let y=j*16+2;
   let ink=(phase/10+i+j)%7; let dx=wave(i*7+j*9,4)-2;
   for (k in 0..5) { let rw=2+2*(4-abs(k-2)*2); box(x-rw+dx,y+k*2,rw*2,1,#577aa0); }
   box(x+dx,y+4,2,2,#e4b980);
 } }
 
}
