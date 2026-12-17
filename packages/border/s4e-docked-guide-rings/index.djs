// border/s4e-docked-guide-rings 0.1.0 - Stamped rings and docked studs chase at uneven spacing on a thin aluminum rail.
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
 box(0,0,192,64,#222c39); box(2,3,188,10,#4e5d69); box(2,51,188,10,#4e5d69);
 for(i in 0..13) {
  let x=i*15-4; let p=(phase+i*13)%75; let y=5+(p/15)%3;
  box(x+1,y,10,5,p<22 ? #a4a695 : #6d7c82); box(x+4,y+1,4,3,#283540);
  box(180-x,57-i%2,9,2,#8b9ba1);
  box(182-x,58-i%2,2+p/36,1,#b7b5a0);
 }
}
