// fx/s3e-sushi-belt 0.1.0 - Different sushi cuts stream past a serving marker on a slow belt loop.
let planeW=192;
let planeH=64;
let exact=true;
let elapsed=0;
let phase=0;
let cycle=4416;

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
 box(0,0,192,64,#152d32); box(0,43,192,12,#285157);
 box(0,43,192,2,#5c8b87); box(0,53,192,2,#5c8b87);
 for (i in 0..8) {
   let x=(i*27+phase)%216-21;
   box(x,37,20,4,#9ec2b7); box(x+2,26,16,11,#eedfc5);
   box(x+2,26,16,3,i%3==0 ? #e98a68 : i%3==1 ? #b46660 : #8ba65b);
   if (i%3==1) { box(x+9,26,4,11,#38483e); }
   box(x+5,47,10,1,#90a39b);
 }
 box(92,12,8,2,#d4aa67); box(95,14,2,5,#d4aa67);
 
}
