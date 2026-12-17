// border/s4e-offset-kiosk-tabs 0.1.0 - Distinct kiosk tabs extend around offset anchor points with a warm inner marker.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3464;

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
 box(0,0,192,64,#2e2837); box(5,2,182,60,#4b4052); box(11,9,170,46,#30293a);
 for(i in 0..6) {
  let x=12+i*30; let q=wave(i*25,13);
  box(x+q,2,10+q/3,4,#c09082); box(170-x-q,58,9+q/2,4,#997784);
 }
 box(6,13,2,37,#9b7180); box(184,13,2,37,#9b7180);
}
