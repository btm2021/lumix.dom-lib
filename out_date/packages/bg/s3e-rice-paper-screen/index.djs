// bg/s3e-rice-paper-screen 0.1.0 - A translucent rice-paper screen shows alternating shadows between thin dowels.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3780;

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
 box(0,0,192,64,#302821);
 for (i in 0..9) { let x=i*22; let lean=wave(i*9,12);
   box(x+1,4,19,56,#5c5442); box(x+3,5,16,54,#8b7a60);
   box(x+3+lean,7,6,50,#75684f); box(x+2,28,17,1,#d1b88c);
 }
 box(0,0,192,4,#493625); box(0,60,192,4,#493625);
 
}
