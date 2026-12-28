// border/s4e-quiet-entry-reed 0.1.1 - Corner latch bars extend independently along the quiet side of the rectangular frame.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3780;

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
 box(0,0,192,64,#25313a);
 box(5,4,182,1,#506f81); box(5,58,182,1,#506f81);
 for(i in 0..4) {
  let u=wave(i*31,25); let x=i%2==0 ? 5 : 187-u-15; let y=i/2==0 ? 3 : 56;
  box(x,y,15+u,2,#8da7af); box(x+2,y+2,12,2,#577e8c);
  box(i%2==0 ? 4 : 187,i/2==0 ? 4 : 50-u/4,2,8+u/4,#97b1ad);
 }
}
