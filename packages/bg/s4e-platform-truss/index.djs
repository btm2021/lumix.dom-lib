// bg/s4e-platform-truss 0.1.0 - Track supports make diagonal steel braces, with a small cadence traveling below the deck.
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
 box(0,0,192,64,#1c2737); box(0,8,192,2,#72838d); box(0,54,192,2,#72838d);
 for(i in 0..8) {
  let x=i*27; box(x+1,8,2,47,#47576d); box(x+23,11,1,43,#4b6270);
  for(j in 0..5) { box(x+6+j*4,10+j*9,3,2,#465968); }
  box(x+(phase+i*2)%19,56,7,1,#99b9ab);
 }
}
