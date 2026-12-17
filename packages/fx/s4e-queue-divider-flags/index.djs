// fx/s4e-queue-divider-flags 0.1.1 - Alternating pennants fold along two fixed queue lanes with bounded opening width.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#282936); box(11,16,168,1,#9c8377); box(11,47,168,1,#788891);
 for(i in 0..9) {
  let x=18+i*18; let q=wave(i*9,10);
  for(j in 0..4) { box(x+j,17+j*2,10-j-q/3,2,#c18c72); box(x-j,45-j*2,9-j-q/3,2,#7caa9e); }
 }
}
