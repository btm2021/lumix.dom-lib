// bg/s3e-bento-stripes 0.1.0 - Bento divider bars reveal alternating side dishes in a structured tray.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3464;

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
 box(0,0,192,64,#2c2019); box(4,4,184,56,#6c4431); box(8,8,176,48,#1d2b26);
 box(107,8,3,48,#87614b); box(110,31,74,3,#87614b);
 let dim=wave(0,17);
 for (i in 0..7) { let x=13+i*13; box(x,13+i%2*3,9,35,#495a3d); box(x+1,13+i%2*3+dim,7,4,#8bb455); }
 box(118,14,12+dim,10,#d8a35d); box(140,38,22,8,#ab5839);
 box(118+dim,43,17,7,#f1baa1); box(151,14,21,8,#697653);
 
}
