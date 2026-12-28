// border/s4e-glass-pier-borders 0.1.0 - Transparent-looking inset bars shimmer on alternating posts and leave the signs legible.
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
 box(0,0,192,64,#1c2c3c); box(9,2,174,2,#4e708c); box(9,59,174,2,#4e708c);
 for(j in 0..8) {
  let y=j*8-2; let q=wave(j*13,7);
  box(2,y,8,7,#3c5c7c); box(4,y+q,3,2,#83b2bd);
  box(182,y,8,7,#3c5c7c); box(185,y+7-q,2,2,#968fbc);
 }
}
