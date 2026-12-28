// bg/s3e-night-arcade 0.1.0 - Alternating stall signs and pavement reflections travel under a dark arcade.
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
 box(0,0,192,64,#131426); box(0,28,192,22,#232441); box(0,51,192,13,#18434a);
 for (i in 0..8) { let x=i*24; let seq=(phase/12+i)%8;
   box(x+1,11,19,15,#393655); box(x+2,12,17,4,seq<2 ? #dc7a4c : #7e454e);
   box(x+8,29,3,18,#10121d); box(x+3,52,3+seq,3,#37636a);
 }
 box(0,25,192,3,#10121d); box(0,48,192,3,#0f111a);
 
}
