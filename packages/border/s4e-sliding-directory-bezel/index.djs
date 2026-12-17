// border/s4e-sliding-directory-bezel 0.1.1 - Modular brushed panels slide past rail rivets without recoloring the central field.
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
  let bx=clamp(x,-2048,2048); let by=clamp(y,-2048,2048);
  let sx=bx*planeW/192;
  let sy=by*planeH/64;
  fill(sx,sy,max(1,(bx+clamp(w,0,2048))*planeW/192-sx),max(1,(by+clamp(h,0,2048))*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#22303c);
 for(i in 0..7) {
  let x=i*31+phase%31-17; let q=wave(i*17,4);
  box(x,2,27,5,#5e7388); box(x+1,3,21,1,#9aabb5); box(x+22,3+q/2,2,2,#c0b3aa);
  box(166-x,56,26,5,#567288); box(168-x,58-q/3,19,1,#9cadae);
 }
 box(3,7,2,50,#859296); box(186,7,2,50,#859296);
}
