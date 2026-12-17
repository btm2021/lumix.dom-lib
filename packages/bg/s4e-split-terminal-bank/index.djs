// bg/s4e-split-terminal-bank 0.1.0 - A field of split-flap cards tilts as independent shutters, leaving a central signage stripe.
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
 box(0,0,192,64,#262a34);
 for(j in 0..3) { for(i in 0..12) {
   let x=2+i*16; let y=2+j*21; let q=(phase+i*17+j*29)%73;
   box(x,y,14,18,#414c55); box(x+1,y+1,12,7,q<27 ? #87908c : #5e656c);
   box(x+2,y+10,10,2+q/17,#686d6c); box(x,y+8,14,2,#1d222b);
 } }
}
