// border/s4e-rounded-block-caps 0.1.0 - Rounded rail caps appear at wide staggered intervals with two stable corner mounting blocks.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4624;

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
 box(0,0,192,64,#252b36); box(0,10,192,1,#5f6a7f); box(0,53,192,1,#5f6a7f);
 for(i in 0..8) {
  let x=i*27+phase%27-17; let w=11+i%3*4;
  box(x+2,3,w-4,5,#9c879d); box(x,4,w,3,#9c879d); box(x+3,5,w-6,1,#c4aab6);
  box(179-x,57,w,3,#7b9fa4);
 }
 box(1,2,3,60,#636e85); box(188,2,3,60,#636e85);
}
