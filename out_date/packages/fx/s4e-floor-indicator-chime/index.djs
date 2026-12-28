// fx/s4e-floor-indicator-chime 0.1.0 - A square elevator lamp climbs four floors and briefly catches a mirrored chime trail.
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
 box(0,0,192,64,#212c33); box(90,5,12,53,#52666f);
 let p=wave(0,43);
 box(86,7+p,20,6,#88b699); box(89,8+p,14,2,#dce2b1);
 for(i in 0..4) { let y=9+i*13; let k=abs(y-p-9);
  box(58,y,22,2,k<6 ? #e9cd94 : #8b8277); box(112,y,22,2,k<9 ? #acc5a1 : #596875);
 }
}
