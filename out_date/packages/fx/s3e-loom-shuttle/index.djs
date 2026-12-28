// fx/s3e-loom-shuttle 0.1.0 - A shuttle trades direction across staggered warp tines with colored woven trails.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#1c253a);
 for (i in 0..16) { let x=11+i*11; box(x,11,1,42,i%2==0 ? #687694 : #4d5576); }
 box(6,10,180,3,#885442); box(6,52,180,3,#885442);
 let x=14+wave(0,149);
 box(11,29,x-9,2,#c17a6c); box(x+7,30,177-x,2,#6e93a1);
 box(x-3,27,13,6,#f5b982); box(x-5,29,17,2,#fbe6ab);
 box(x+2,29,2,2,#793825);
 
}
