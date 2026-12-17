// border/s4e-clockwise-floor-pins 0.1.0 - A sparse chain of bright pins travels clockwise around fixed dim position markers.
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
 box(0,0,192,64,#212b36); let pass=phase/5;
 for(i in 0..24) { let xi=5+i*8;
  box(xi,4,2+(i==pass ? 3 : 0),2,i==pass ? #d2c489 : #6e8596);
  box(185-xi,58,2+(i==(pass+12)%24 ? 3 : 0),2,i==(pass+12)%24 ? #c5a997 : #6e8596);
 }
 for(j in 0..6) { box(4,11+j*8,2,2,#a69289); box(186,11+j*8,2,2,#a69289); }
}
