// fx/s4e-exit-turnstile 0.1.1 - Two moving turnstile spokes pass over a rigid central post under the exit marker.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#202839); box(39,50,112,4,#596f79); box(92,17,8,34,#799aa2);
 let x=wave(0,35); let z=wave(53,22);
 for(i in 0..11) {
  box(92-x*i/9,30+i*z/17,3,2,#acbcae); box(97+(35-x)*i/9,32-i*z/17,3,2,#7ba994);
 }
 box(91,26,10,7,#bed9bc); box(72,10,48,3,#8a9380);
}
