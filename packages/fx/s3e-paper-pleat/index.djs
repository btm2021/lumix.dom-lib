// fx/s3e-paper-pleat 0.1.0 - Pleated paper alternates fold heights from a moving hinge line.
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
 box(0,0,192,64,#26243a);
 for (i in 0..13) {
   let x=17+i*12; let q=wave(i*7,26); let yt=7+q/2;
   box(x,yt,6,44-q/2,i%2==0 ? #a96777 : #7f526c); 
   box(x+6,yt+4,5,44-q/2,#533c63);
   box(x+1,yt,5,2,#f1a998); box(x,51,11,1,#ba7991);
 }
 
}
