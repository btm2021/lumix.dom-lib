// border/s4e-frame-handrail-riser 0.1.0 - Stepped handrail shapes climb at both sides while the central message stays still.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=5184;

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
 box(0,0,192,64,#202c35); box(18,5,156,1,#5c7e88); box(18,59,156,1,#5c7e88);
 for(i in 0..7) {
  let x=3+i*2; let y=5+i*8; let waveY=wave(i*12,3);
  box(x,y+waveY,5,3,#70a1a1); box(x+4,y+waveY,1,7,#6e8e98);
  box(184-x,56-y+waveY,5,3,#91a79d); box(184-x,52-y+waveY,1,7,#8d9b97);
 }
}
