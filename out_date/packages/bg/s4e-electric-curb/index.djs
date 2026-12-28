// bg/s4e-electric-curb 0.1.0 - Dashed curb lanes run in opposite directions with slow block-edge reflection.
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
 box(0,0,192,64,#172a31); box(0,7,192,1,#31606b); box(0,56,192,1,#31606b);
 for(i in 0..11) {
  let plus=i*21+phase%21-15; let minus=i*21-phase%21;
  box(plus,4,8+i%3,3,#7e9b8d); box(plus+1,5,3,1,#dde7a1);
  box(minus,57,11,3,#467f86); box(minus+5,58,3,1,#9ac6bb);
 }
 box(0,14,192,1,#315464); box(0,49,192,1,#315464);
}
