// fx/s3e-tea-whisk 0.1.0 - Independent whisk tines oscillate beside the bowl and make short surface ripples.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#17272a); box(38,39,116,11,#556c46); box(47,50,98,5,#365746);
 box(42,38,109,2,#a1af63); box(61,37,73,2,#a5d177);
 let pivot=83+wave(0,20);
 box(pivot,4,6,13,#d0a77e);
 for (i in 0..11) { let x=pivot-25+i*5; let q=wave(15+i*2,12); box(x,16+q/2,2,18-q/2,#c58b5d); box(x+1,29,4,2,#f4cd8f); }
 for (i in 0..4) { let x=63+i*21+wave(i*9,6); box(x,35+i%2,9,1,#e1e3a3); }
 
}
