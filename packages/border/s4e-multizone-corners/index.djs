// border/s4e-multizone-corners 0.1.0 - Each corner has its own shape and track color, then releases a small pulse into the rail.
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
 box(0,0,192,64,#232a36); box(22,4,148,1,#6a6b84); box(22,59,148,1,#6a6b84);
 box(4,4,23,3,#9c6a82); box(4,4,3,22,#9c6a82);
 box(160,4,28,3,#6e9e9a); box(185,4,3,16,#6e9e9a);
 box(4,56,19,4,#b5956f); box(4,44,3,15,#b5956f);
 box(156,58,31,2,#819dbc); box(185,39,2,21,#819dbc);
 let p=wave(0,71); box(19+p,4,6,1,#c58288); box(165-p,59,6,1,#b69ba8);
}
