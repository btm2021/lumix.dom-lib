// fx/s3e-dumpling-fold 0.1.0 - A fixed dumpling crescent grows its pinched folds from opposite tips.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3952;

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
 box(0,0,192,64,#211b1a); box(48,49,96,2,#964e35);
 for (i in 0..12) { let di=abs(i-6); let x=51+i*7; let y=22+di*2; let ht=25-di*3;
   box(x,y,8,ht,#b96d44); box(x,y,8,ht-3,#efbe7d);
   let pleat=(phase/4+di*3)%32;
   box(x+1,y+2,2,2+pleat/6,#906646);
   if (pleat<13) { box(x+2,y+1,5,2,#fff2bc); }
 }
 
}
