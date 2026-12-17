// border/s3e-paper-tab 0.1.0 - Cardstock tabs telescope in to mark four orthogonal corners.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=5112;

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
 box(0,0,192,64,#2d222a); box(11,7,170,50,#3c2f36);
 for (i in 0..4) { let reach=10+wave(i*37,21); let high=5+i%2*2;
   let x=i%2==0 ? 1 : 191-reach; let y=i<2 ? 1 : 63-high;
   box(x,y,reach,high,#c3977c); box(x+3,y+1,reach-5,1,#f2cf9f);
   box(i%2==0 ? reach-1 : x-1, y,3,high,#7c605b);
 }
 box(8,12,1,41,#86645f); box(183,12,1,41,#86645f);
 
}
