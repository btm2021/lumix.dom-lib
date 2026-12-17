// fx/s4e-ticket-shear-motion 0.1.1 - A ticket draws from an open slot then a sloped shear cuts its perforated end.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4624;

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
 box(0,0,192,64,#1e2836);
 box(38,20,116,24,#556270); box(45,25,102,6,#1a232d);
 let p=wave(0,25);
 box(68,28,53,p,#bb9e77); box(72,31,45,max(1,p-4),#e2cda2);
 for(i in 0..10) { if(p>10) { box(72+i*4,25+p,1,2,#695c55); } }
 let arm=wave(59,21);
 for(i in 0..6) { box(115+i*4,31-i*2+arm/3,4,2,#a7b4b1); }
}
