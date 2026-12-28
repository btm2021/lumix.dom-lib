// typo/s3e-rice-sign 0.1.0 - Individual letters settle into a shallower second baseline, then rise together.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=5680;
let base: color=#b6c1a0;
let lit: color=#f2d3a3;
export function s3e_rice_sign_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_rice_sign_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_rice_sign_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let late=(p+i*11)%128; let off=late<64 ? late/8 : (127-late)/8;
  letters[i].y=yy[i]+off-3;
  letters[i].alpha=clamp(255-off*8,175,255);
  letters[i].color=mix(base,lit,fix((i%2+1)*off)/16);
 
  i++;
 }
}
