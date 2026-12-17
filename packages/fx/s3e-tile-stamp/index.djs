// fx/s3e-tile-stamp 0.1.0 - A descending square stamp leaves tiled marks with bright outlines in its wake.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4780;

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
 box(0,0,192,64,#3b2725);
 for (i in 0..10) { let x=8+i*18; let hot=(phase/7+3*i)%24;
   box(x,41,15,16,#78564b); box(x+3,44,9,10,hot<8 ? #d58e65 : #9b6653);
   box(x+6,46,3,6,#573c36);
 }
 let heel=wave(0,19); let xx=76+(phase/25)%35;
 box(xx+10,5+heel,8,12,#a77553); box(xx,16+heel,27,7,#b37f63);
 box(xx+2,21+heel,23,2,#ecc792);
 
}
