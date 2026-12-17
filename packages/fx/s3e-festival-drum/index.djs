// fx/s3e-festival-drum 0.1.0 - A pair of beaters strikes a barrel drum followed by offset rim reflections.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4050;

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
 box(0,0,192,64,#291c2a); box(60,36,72,17,#925454); box(55,32,82,5,#d7a166);
 box(56,53,80,4,#bd7758);
 for (i in 0..8) { let x=62+i*9; box(x,38,2,2,#f1cd8b); box(x,49,2,2,#f1cd8b); }
 let left=wave(0,14); let right=wave(53,14);
 for (j in 0..8) { box(60+j*3,6+left+j*2,5,2,#f0bd94); box(128-j*3,8+right+j*2,5,2,#e7ac8a); }
 box(83,34+(left+right)%3,27,1,#ffdf9f);
 
}
