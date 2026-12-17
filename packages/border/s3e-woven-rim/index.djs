// border/s3e-woven-rim 0.1.0 - Herringbone stitches alternate sides of a narrow woven tray rim.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4416;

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
 box(0,0,192,64,#2a2420); box(2,2,188,60,#664831); box(10,10,172,44,#2b2621);
 for (i in 0..17) { let x=i*12-5; let q=(phase/5+i)%12; 
   for (j in 0..4) { box(x+j*2,3+j,5,1,q<4 ? #e5ba78 : #af8860); box(186-x-j*2,59-j,5,1,#9f7955); }
 }
 for (k in 0..7) { box(4,k*9,3,4,#987854); box(185,k*9+3,3,4,#987854); }
 
}
