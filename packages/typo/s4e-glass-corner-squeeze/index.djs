// typo/s4e-glass-corner-squeeze 0.1.0 - Each half of a word alternates its spacing around a glass corner ripple.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4570;
let base: color=#93bdb6;
let lit: color=#e5c593;
export function s4e_glass_corner_squeeze_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_glass_corner_squeeze_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_glass_corner_squeeze_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=wave(p+i*29,64,18);
  let signum=i%2==0 ? 1 : -1;
  letters[i].x=xx[i]+signum*q/6;
  letters[i].y=yy[i]-q/7;
  letters[i].color=mix(base,lit,fix(q)/18);
  letters[i].alpha=168+q*4;
 
  i++;
 }
}
