// bg/s4e-ticket-redaction 0.1.0 - Offset ticket strips and redaction bars march in alternating lanes with perforation trails.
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
 box(0,0,192,64,#2d2930);
 for(j in 0..5) {
  let x=(j*37+phase)%67-14; let y=4+j*12;
  box(x,y,124,7,#655143); box(x+3,y+1,89,1,#a4835f); box(x+23,y+4,48,2,#3b3135);
  for(i in 0..7) { box(x+102+i*3,y+3,1,3,#bf9c6a); }
 }
}
