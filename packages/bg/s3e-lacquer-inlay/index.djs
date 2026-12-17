// bg/s3e-lacquer-inlay 0.1.0 - Small pearl inlays rotate brightness across nested dark lacquer fields.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4416;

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
 box(0,0,192,64,#2c1820);
 box(5,4,182,56,#6a2627); box(8,6,176,52,#3a181e);
 box(21,12,150,40,#4b2027); box(22,13,148,38,#351820);
 for (i in 0..12) {
   let x=11+i*15; let y=i%2==0 ? 6 : 54;
   let k=(phase/5+i)%12; box(x,y,2+k/3,2,#aa865f);
   box(x+1,y+1,k<6 ? 1 : 3,1,#f0d59f);
   box(x+2,63-y-2,3,2,#bea07d);
 }
 
}
