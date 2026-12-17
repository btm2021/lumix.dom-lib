// fx/s4e-lantern-pickup-pager 0.1.0 - A row of rectangular pickup lanterns illuminates one window at a time without harsh blinks.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#32273a); box(23,11,148,2,#937a79);
 for(i in 0..7) {
  let x=28+i*20; let n=(phase/3+7*i)%43;
  box(x+5,12,1,11,#958078); box(x,23,12,21,n<11 ? #e0a26e : n<25 ? #ae725d : #835768);
  box(x+1,21,10,2,#74535d); box(x+1,44,10,2,#ae7b72);
  box(x+3,30+n/9,6,2,#ffd69b);
 }
}
