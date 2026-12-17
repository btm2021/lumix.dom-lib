// typo/s3e-jade-rhythm 0.1.0 - A returning three-letter trail carries a jade highlight without hiding the word.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4710;
let base: color=#8bb697;
let lit: color=#e3dea0;
export function s3e_jade_rhythm_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_jade_rhythm_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_jade_rhythm_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let lead=wave(p,64,3*n)/3;
  let dist=abs(lead-i); let level=clamp(4-dist,0,4);
  letters[i].y=yy[i]+level/2;
  letters[i].color=mix(base,lit,fix(level*level)/16);
  letters[i].alpha=152+25*level;
 
  i++;
 }
}
