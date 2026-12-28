// typo/s4e-alley-cross-sign 0.1.0 - The inside of an alley word drifts out while the outer characters tilt toward the guide rail.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4610;
let base: color=#9da5c4;
let lit: color=#c5e0bb;
export function s4e_alley_cross_sign_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_alley_cross_sign_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_alley_cross_sign_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let offset=wave(p,64,14);
  let signum=i<n/2 ? -1 : 1; let edge=abs(2*i-n+1);
  letters[i].x=xx[i]+signum*(offset/4+edge/3);
  letters[i].y=yy[i]+(edge*offset)/24;
  letters[i].alpha=201+min(54,3*offset+edge);
  letters[i].color=edge<3 ? lit : base;
 
  i++;
 }
}
