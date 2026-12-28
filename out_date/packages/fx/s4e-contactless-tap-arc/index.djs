// fx/s4e-contactless-tap-arc 0.1.0 - A card approaches the reader and opens four stair-stepped contactless signal arcs.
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
 box(0,0,192,64,#262a35);
 box(107,18,28,31,#66748a); box(111,22,20,12,#243448); box(115,24,11,3,#93bfaa);
 let p=wave(0,26); box(47+p,33,28,12,#bf8d7d); box(50+p,35,20,2,#efc697);
 for(i in 0..5) {
  let radius=4+3*i; let q=(phase+i*12)%67;
  box(102-radius,30-i*3,2,4,q<31 ? #8dab9c : #64858a);
  box(103-radius,36+i*2,2,3,#7ba99c);
 }
}
