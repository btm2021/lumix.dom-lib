// fx/s4e-taxi-roof-hail 0.1.0 - A compact taxi marker crests across a pickup lane while a roof light alternates color.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3072;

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
 box(0,0,192,64,#282a37); box(11,50,171,2,#7d806d); box(11,54,171,1,#484b50);
 let x=44+wave(0,95);
 box(x-16,37,32,9,#d29c53); box(x-9,32,19,5,#e6be70); box(x-6,32,6,3,#715f65);
 box(x-13,43,6,5,#342e39); box(x+7,43,6,5,#342e39);
 box(x-3,28,7,3,phase%47<24 ? #eee2a0 : #947b4d);
 box(x+14,40,5,2,#f8dba2); box(x-19,40,4,2,#ba6c61);
}
