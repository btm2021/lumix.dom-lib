// fx/s3e-steam-basket 0.1.0 - Four vapour tracks curl above a bamboo steamer with separated lids and rails.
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
  let sx=x*planeW/192;
  let sy=y*planeH/64;
  fill(sx,sy,max(1,(x+w)*planeW/192-sx),max(1,(y+h)*planeH/64-sy),c);
}
export function paint() {
 box(0,0,192,64,#231c27);
 box(48,42,96,13,#7e5539); box(42,40,108,3,#e0b271);
 box(48,53,96,2,#bc7b50); box(54,38,84,2,#c08456);
 for (i in 0..12) { box(49+i*8,44,1,8,#a37551); }
 for (j in 0..5) { for (i in 0..4) { 
   let p=(phase/3+j*5+i*8)%38; let x=60+j*17+wave(i*7+j*3,11)-5;
   box(x,37-p,3+i%2,2,p<21 ? #cebfc0 : #796d83);
 } }
 
}
