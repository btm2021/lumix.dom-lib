// bg/s4e-phosphor-service 0.1.0 - Stepped phosphor panes reveal cell elements on independent levels and stay readable behind a label.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#112924);
 for(i in 0..8) {
  let x=i*24; let q=(phase/3+i*7)%27;
  box(x+2,3,20,56,#203d32); box(x+4,5,16,2,#4b7053);
  box(x+5,53-q,2,q,#67ad75); box(x+9,54-q/2,6,q/2,#365a46);
  box(x+12,14+q,3,1,#a2d889);
 }
}
