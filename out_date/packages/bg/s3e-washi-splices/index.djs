// bg/s3e-washi-splices 0.1.0 - Tinted washi fibres travel past staggered tearing edges in offset sheets.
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
 box(0,0,192,64,#161720);
 box(0,0,64,64,#29272b); box(64,0,62,64,#303039); box(126,0,66,64,#202a2d);
 let drift = wave(0,14)-7;
 for (j in 0..8) { let yy=j*8; let xx=58+drift+(j*7)%12; box(xx,yy,8,8,#656052); box(133-drift-j%3,yy,4,8,#495e57); }
 for (i in 0..12) { let x=(i*19+phase/4)%188; box(x, (i*17+8)%61,2+i%4,1,#a89a7d); }
 
}
