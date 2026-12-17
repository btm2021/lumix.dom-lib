// fx/s3e-mochi-press 0.1.1 - A bouncy mochi unit compresses under a wooden press and releases with a rebound.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#2b202d); box(29,48,134,6,#745049);
 let squeeze=wave(0,22); let xl=69-squeeze/2;
 box(xl,28+squeeze/3,192-xl*2,18-squeeze/3,#f0b5c5);
 box(xl+5,25+squeeze/3,182-xl*2,6,#ffd4d9);
 box(59,17+squeeze/2,74,5,#ad7049); box(93,6,6,14+squeeze/2,#cb935f);
 for (i in 0..7) { box(39+i*18,42+(i*11+phase/3)%5,2,1,#e1b4a0); }
 
}
