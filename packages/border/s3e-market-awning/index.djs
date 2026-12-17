// border/s3e-market-awning 0.1.0 - Scalloped striped shade hems slide above two steady edge posts.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#243133);
 for (i in 0..13) { let x=i*16-phase/6%16; let light=i%2==0;
   box(x,0,16,7,light ? #c97e66 : #7c5b57);
   box(x+1,7,14,2,light ? #d89678 : #8e6e6a);
   box(x+3,9,10,1,light ? #dfae88 : #a68076);
   box(x,58,14,2,light ? #7d6b59 : #51645a);
 }
 box(3,12,3,45,#717d5c); box(186,12,3,45,#717d5c);
 
}
