// fx/s4e-directory-shutter 0.1.0 - Individual index tiles tilt around a hinge with a stepped delay across the row.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=5112;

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
 box(0,0,192,64,#26253b); box(29,15,134,35,#54485f);
 for(i in 0..6) {
  let x=35+i*20; let q=wave(i*23,11);
  box(x,19+q/2,16,11-q/2,#9e808f); box(x,31,16,13-q/2,#655670);
  box(x+5,21+q,6,3,#c6aea8); box(x,30,16,1,#392f46);
 }
}
