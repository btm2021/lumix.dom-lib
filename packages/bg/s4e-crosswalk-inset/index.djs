// bg/s4e-crosswalk-inset 0.1.1 - Soft fill travels along diagonal reflective crossings above a dark central curb.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4624;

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
 box(0,0,192,64,#262732);
 let p=wave(0,25);
 for (i in 0..10) { let x=i*20-5;
  for (j in 0..3) { let r=(i*7+j*11+phase)%58;
   box(x+j*4,2+j*5,9,4,r<20 ? #aa9d7a : #696457);
   box(x-j*3,58-j*5,8,3,r<18 ? #bf7f68 : #6b4b50);
  }
 }
 box(0,17+p/9,192,1,#4b4b55);
}
