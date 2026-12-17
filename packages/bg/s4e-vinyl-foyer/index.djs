// bg/s4e-vinyl-foyer 0.1.0 - Long offset groove segments move across a circular record cutout and center spindle.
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
 box(0,0,192,64,#222032);
 for (i in 0..12) {
  let x=17+i*14; let y=3+abs(i-6)*4; let s=wave(i*11,6);
  box(x,y,8,1,#563f61); box(x+1,y+3,8,1,#715478);
  box(183-x,61-y,8,1,#513d5c); box(180-x,59-y,8,1,#745679);
  box(x+s,y+2,3,1,#a96684);
 }
 box(89,15,14,34,#403754); box(94,17,4,27,#826189); box(10+phase,8,8,2,#d89fa4);
}
