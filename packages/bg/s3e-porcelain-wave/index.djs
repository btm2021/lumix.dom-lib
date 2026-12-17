// bg/s3e-porcelain-wave 0.1.1 - Porcelain blue wave traces overlap in rhythmic rows but leave open negative space.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#173147);
 for (j in 0..5) { let y=3+j*13; for (i in 0..8) {
   let x=i*25 - (phase/3+j*7)%25;
   let grow=3+wave(i*11+j*4,10)/3;
   box(x,y+7,19,1,#375e78); box(x+3,y+4,12,1,#5989a4);
   box(x+7,y+1,6,1,#9dc4cc); box(x+16,y+6-grow,3,1,#d3d2a8);
 } }
 
}
