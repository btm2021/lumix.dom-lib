// typo/s3e-festival-rollcall 0.1.0 - A conveyor-like highlight moves by digit groups while spacing alternates by seat.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4230;
let base: color=#df9ea2;
let lit: color=#ffe1ac;
export function s3e_festival_rollcall_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_festival_rollcall_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_festival_rollcall_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let slot=(p/16+i/2)%8; let move=slot<4 ? slot : 7-slot;
  letters[i].x=xx[i]+(i%2==0 ? -move : move);
  letters[i].y=yy[i]+(slot==0 || slot==6 ? 4 : 0);
  letters[i].alpha=slot==0 || slot==7 ? 255 : 189;
  letters[i].color=slot==0 || slot==7 ? lit : base;
 
  i++;
 }
}
