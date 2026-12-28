// border/s4e-braided-passage 0.1.0 - Two colored streams braid along the rails with a chain of separated transfer nodes.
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
 box(0,0,192,64,#1d2738);
 for(i in 0..16) {
  let x=i*12; let up=wave(i*15,7);
  box(x,3+up,9,1,#87b5b2); box(x,11-up,9,1,#474f79);
  box(x,60-up,9,1,#b18e9e); box(x,52+up,9,1,#715f87);
  if(up<3) { box(x+4,9-up,3,1,#dacda8); }
 }
}
