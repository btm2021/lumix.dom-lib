// fx/s4e-counter-bell-shiver 0.1.0 - A small call bell rocks inside a stationary counter slot and propagates stepped rings.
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
 box(0,0,192,64,#302834); box(44,50,103,5,#755c66); box(64,45,65,5,#ad8d73);
 let x=93+wave(0,10)-5; let p=phase/8;
 box(x-16,30,37,14,#ad8c73); box(x-12,26,28,4,#d2aa87); box(x,21,6,4,#ecd6a6);
 for(i in 0..5) { let d=17+i*5+p/2;
   box(x-d,27-i*2,3,1,i%2==0 ? #e7b583 : #9e7e79); box(x+d,29-i*2,3,1,#d0a184); }
}
