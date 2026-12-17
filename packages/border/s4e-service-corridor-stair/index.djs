// border/s4e-service-corridor-stair 0.1.0 - Contrasting stair blocks carry a soft indexed light up both persistent side rails.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4050;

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
 box(0,0,192,64,#293039); box(7,6,178,1,#8b838b); box(7,58,178,1,#8b838b);
 for(j in 0..7) {
  let y=5+j*9; let h=wave(j*17,7); let x=3+j%3*2;
  box(x,y,12,4,#657f8d); box(x+2+h,y,3,2,#a7b8b3);
  box(179+x/2,59-y,11,4,#7f657c); box(185-h,60-y,3,2,#bea1a5);
 }
}
