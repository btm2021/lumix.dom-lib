// border/s4e-delivery-stubs 0.1.1 - Tab numbers are shaped by perforation and a moving cut line along two short route segments.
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
 box(0,0,192,64,#2b2835);
 for(i in 0..9) {
  let x=8+i*20; let p=wave(i*11,6);
  box(x,3,16,7,#7a625e); box(x+2,4+p/3,11,2,#c6a381);
  box(x+12,4,1,5,#3f3441); box(x+5,7,2,2,#9b776b);
  box(176-x,53,16,8,#6a5a61); box(180-x+p,55,4,3,#baa095);
 }
}
