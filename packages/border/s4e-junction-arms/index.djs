// border/s4e-junction-arms 0.1.0 - Moving tricolor conduction paths bend inward at corners without hiding the main title.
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
 box(0,0,192,64,#192c36);
 for (i in 0..4) {
  let p=wave(i*36,34); let x=i%2==0 ? 4 : 188-p-12; let y=i/2==0 ? 4 : 56;
  box(x,y,p+12,3,#5c8d93);
  let k=i%2==0 ? x+2 : x+p+9;
  box(k,i/2==0 ? 4 : 44,2,15,#639e99); box(x+4,y+1,3+p/5,1,#dbbc8a);
 }
}
