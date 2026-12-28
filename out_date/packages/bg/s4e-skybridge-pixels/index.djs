// bg/s4e-skybridge-pixels 0.1.1 - Suspended glass bays catch a purple-green reflected train moving under the bridge.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#261f35); box(0,16,192,2,#61526d); box(0,47,192,4,#403a55);
 for (i in 0..12) {
  let x=i*17; let y=16+(i%3)*3; let sh=wave(i*19,19);
  box(x+2,y+2,13,26-i%3*2,#473d5a); box(x+2,y+4+sh,13,2,#887a9a);
  box(x+5,51,5+sh/4,2,#607d79);
 }
}
