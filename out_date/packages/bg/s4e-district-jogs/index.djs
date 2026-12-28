// bg/s4e-district-jogs 0.1.0 - Orthogonal alley jogs and sparse corner lights brighten independent sightlines.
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
 box(0,0,192,64,#172a37);
 for(i in 0..8) {
  let x=i*25; let a=wave(i*14,17); let y=7+i%3*7;
  box(x,y,17,2,#536588); box(x+15,y,2,21,#536588);
  box(x+6,y+19,11,2,#829199); box(x+5,y+19,2,15,#829199);
  box(x+5,y+a,3,2,#e3ad68); box(x+15,y+22-a,2,2,#db9264);
 }
}
