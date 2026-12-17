// border/s3e-lacquer-corner 0.1.0 - Warm lacquer corners grow by different extents without drawing over the title.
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
 box(0,0,192,64,#27171d);
 let lon=11+wave(0,37); let vert=7+wave(40,16);
 for (i in 0..4) { let x=i%2==0 ? 3 : 189-lon; let y=i<2 ? 3 : 58;
   box(x,y,lon,3,#a04a45); box(x+2,y+1,lon-4,1,#e3a87a);
   let u=i%2==0 ? 3 : 186; let v=i<2 ? 3 : 61-vert;
   box(u,v,3,vert,#a04a45); box(u+1,v+2,1,vert-4,#e3a87a);
   box(u-1,y-1,5,5,#d09a68);
 }
 box(65,4,62,1,#704640); box(65,59,62,1,#704640);
 
}
