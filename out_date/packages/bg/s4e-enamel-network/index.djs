// bg/s4e-enamel-network 0.1.0 - Three broad enamel transit lines carry alternating moving lights across staggered junctions.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=3952;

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
 box(0,0,192,64,#152727);
 box(0,13,87,5,#226d66); box(82,13,5,29,#226d66); box(82,37,110,5,#226d66);
 box(0,49,109,4,#7e583d); box(104,30,5,19,#7e583d); box(104,30,88,4,#7e583d);
 box(0,21,119,3,#55436b); box(116,5,3,19,#55436b);
 let p=phase*2%182; let k=wave(71,82);
 box(p,p<82 ? 14 : 38,5,3,#95e4c4); box(9+k,49,6,3,#e9ae74);
 box(115-wave(12,103),21,4,3,#ae93c4);
 for(i in 0..6) { box(7+31*i,(i%2)*24+10,3,6,#c9b78d); }
}
