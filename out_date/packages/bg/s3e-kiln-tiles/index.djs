// bg/s3e-kiln-tiles 0.1.0 - Square kiln cells warm one by one in a stepped brick-wall firing pattern.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#2b1b1a);
 for (j in 0..4) {
   for (i in 0..8) {
     let x=i*24+j%2*12; let y=j*16;
     let heat=(i*12+j*21+phase)%128;
     box(x+1,y+1,21,13,heat<20 ? #bf532d : heat<48 ? #74382b : #483031);
     box(x+3,y+3,10,1,heat<32 ? #f49b5a : #6c4b44);
   }
 }
 
}
