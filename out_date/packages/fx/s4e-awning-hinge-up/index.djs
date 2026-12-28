// fx/s4e-awning-hinge-up 0.1.0 - A storefront awning lifts around its rail while the two doors separate behind it.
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
 box(0,0,192,64,#272436); box(45,12,101,43,#5b4b58); box(48,21,95,32,#382f41);
 let up=wave(0,15); let open=wave(64,19);
 box(73-open,24,22,26,#577873); box(97+open,24,22,26,#577873);
 for(i in 0..10) {
  let x=49+i*10; let y=11+up+i%2*2; box(x,y,8,8-up/3,i%2==0 ? #d9786c : #ba8d79);
 }
 box(44,53,103,3,#846a75);
}
