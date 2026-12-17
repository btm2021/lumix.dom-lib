// fx/s4e-pickup-handoff 0.1.1 - Two conveyor lanes hand a small parcel off to a moving lower tray.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=5184;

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
 box(0,0,192,64,#2b2832); box(23,28,69,3,#606d78); box(93,42,77,3,#606d78);
 let p=phase*13/16;
 let y=p<46 ? 20 : p<65 ? 20+(p-46)/2 : 34;
 box(37+p,y,17,11,#b38362); box(39+p,y,12,2,#f0bf8d); box(44+p,y+1,3,9,#765b60);
 for(i in 0..8) { box(25+i*8,30,2,4,#877a73); box(99+i*8,45,2,4,#877a73); }
}
