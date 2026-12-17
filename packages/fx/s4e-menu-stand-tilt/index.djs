// fx/s4e-menu-stand-tilt 0.1.1 - An A-frame menu silhouette changes viewing angle without hiding the line item.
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
 box(0,0,192,64,#292635);
 let swing=wave(0,36);
 box(76+swing/2,13,37-swing/3,29,#906e72); box(78+swing/2,16,33-swing/3,21,#514a60);
 for(i in 0..4) { box(81+swing/2,18+i*4,19-i*2,1,#d7b58d); }
 for(j in 0..8) { box(76+swing/2-j*2,41+j,4,2,#a78372); box(109+swing/5+j*2,41+j,4,2,#806a78); }
 box(61,56,76,1,#6d6570);
}
