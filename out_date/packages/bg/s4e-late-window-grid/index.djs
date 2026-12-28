// bg/s4e-late-window-grid 0.1.0 - Horizontal shopfront glazing picks up a backward sweep of bundled window reflections.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3780;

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
 box(0,0,192,64,#211e3a); box(0,46,192,7,#252942); box(0,55,192,3,#424767);
 for(i in 0..9) {
  let x=i*22; let p=(phase+11*i)%79; let h=5+i%3*4;
  box(x+2,h,19,37-h,#313141); box(x+4,h+2,14,12,#594f65);
  box(x+6,31-(p/8),7,1,#c18f93); box(x+2,49+p/14,3,1,#87657d);
  if(p<41) { box(x+5,h+3,2,20,#736f83); }
 }
}
