// typo/s3e-sumi-centering 0.1.0 - Glyphs compress toward the midpoint and return at different opacities.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3860;
let base: color=#93b59a;
let lit: color=#f0d5a4;
export function s3e_sumi_centering_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_sumi_centering_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_sumi_centering_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let reach=24-wave(p,48,24); let d=i*2-(n-1);
  letters[i].x=xx[i]-d*reach/10;
  letters[i].alpha=255-min(abs(d)*reach/2,125);
  letters[i].color=mix(base,lit,fix(24-reach)/24);
 
  i++;
 }
}
