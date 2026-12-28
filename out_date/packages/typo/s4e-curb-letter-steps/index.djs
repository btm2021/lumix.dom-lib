// typo/s4e-curb-letter-steps 0.1.0 - Offset glyphs settle onto a stair-stepped curb in order of distance from each endpoint.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3970;
let base: color=#b1bdc3;
let lit: color=#e7b084;
export function s4e_curb_letter_steps_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_curb_letter_steps_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_curb_letter_steps_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let dis=abs(2*i-n+1);
  let beat=wave((p/5+dis*3)%26,13,13);
  letters[i].y=yy[i]+(dis*7+beat)/9-3;
  letters[i].alpha=220+2*beat;
  letters[i].color=mix(base,lit,fix(beat)/13);
 
  i++;
 }
}
