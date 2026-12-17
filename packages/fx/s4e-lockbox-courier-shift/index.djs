// fx/s4e-lockbox-courier-shift 0.1.1 - A locker bank opens a narrow door, with a parcel rising in the announced bay.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4780;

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
 box(0,0,192,64,#202c37); box(42,9,108,47,#485b68);
 for(i in 0..6) {
  let x=44+i*17; let n=(phase+i*14)%90;
  box(x,11,15,42,#648b92); box(x+2,13,10,13,#3e515f);
  let d=n<36 ? 2+wave(i*11,9) : 12;
  box(x+2,29,d,20,#223746); box(x+3+d/3,37-d/3,max(1,d-2),8,#ba9b73);
  box(x+11,36,1,5,#a0b8b5);
 }
}
