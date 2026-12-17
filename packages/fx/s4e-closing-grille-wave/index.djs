// fx/s4e-closing-grille-wave 0.1.0 - A lattice grille rolls down a shopfront, keeping both doorway posts fixed.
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
 box(0,0,192,64,#222c39); box(51,10,90,49,#54495e); box(56,13,80,43,#3a394f);
 let d=wave(0,34);
 box(57,14,78,d,#586777);
 for(i in 0..12) { let y=15+3*i; if(y<d+14) {box(58,y,76,1,#8a989b);} }
 box(82,15+d,28,3,#b5a28c); box(93,18+d,6,3,#dbc096);
}
