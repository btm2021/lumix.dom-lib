// border/s3e-coin-knot 0.1.0 - Open-centre coins ride an offset threaded route instead of a flat marquee.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3780;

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
 box(0,0,192,64,#2a1d27); box(0,7,192,1,#8a4c45); box(0,56,192,1,#8a4c45);
 for (i in 0..10) { let x=i*21+phase%21-14; let y=2+i%2*2+wave(i*9,4);
   box(x+2,y,7,1,#ca9964); box(x,y+1,11,5,#b17751); box(x+2,y+6,7,1,#ca9964);
   box(x+4,y+2,3,3,#452e2d);
   box(181-x,58-i%2*2,11,3,#c88e5b); box(185-x,59-i%2*2,3,1,#553139);
 }
 
}
