// typo/s4e-parcel-launch 0.1.0 - A robust caption briefly pops successive glyphs upward, leaving its pickup code readable.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3500;
let base: color=#c4abaa;
let lit: color=#ffe0a7;
export function s4e_parcel_launch_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_parcel_launch_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_parcel_launch_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=(p+i*14)%128; let lift=q<24 ? q/3 : q<56 ? (56-q)/4 : 0;
  letters[i].y=yy[i]-lift;
  letters[i].x=xx[i]+(i%2==0 ? lift/4 : -lift/4);
  letters[i].alpha=218+lift*3;
  letters[i].color=lift>=4 ? lit : base;
 
  i++;
 }
}
