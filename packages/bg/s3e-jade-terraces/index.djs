// bg/s3e-jade-terraces 0.1.0 - Water catches hard highlights on alternating jade terraces and flooded steps.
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
 box(0,0,192,64,#122a29);
 for (j in 0..7) { let y=j*9; let x=10+j*10;
   box(x,y,181-x,7,j%2==0 ? #376352 : #214a47);
   box(x+3,y+1,168-x,1,#477c67);
   let xp=x+(phase+(j*27))%(170-x);
   box(xp,y+1,11+j%3*3,1,#87d5a0);
 }
 box(0,56,192,7,#203e3a);
 
}
