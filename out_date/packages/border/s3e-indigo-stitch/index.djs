// border/s3e-indigo-stitch 0.1.0 - Offset cross stitches draw along the top rail and unravel along the bottom.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3464;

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
 box(0,0,192,64,#232943); box(1,2,190,60,#35466c); box(7,9,178,46,#1b2a46);
 for (i in 0..19) { let x=i*10; let u=(phase/9+i)%17;
   box(x,4,5,1,u<4 ? #d9d0b5 : #778cac); box(x+3,5,4,1,#a4b0be);
   box(186-x,58,6,1,u<6 ? #d9d0b5 : #778cac);
 }
 for (j in 0..8) { box(4,j*8,1,4,#9daabe); box(187,j*8+4,1,3,#9daabe); }
 
}
