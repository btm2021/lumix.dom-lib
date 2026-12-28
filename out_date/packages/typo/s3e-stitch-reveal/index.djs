// typo/s3e-stitch-reveal 0.1.0 - One offset stitch lifts each letter and leaves the adjacent letters half-lit.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3650;
let base: color=#ab9bd4;
let lit: color=#f2bb9e;
export function s3e_stitch_reveal_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_stitch_reveal_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_stitch_reveal_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=p*n/128; let gap=abs(q-i);
  letters[i].y=yy[i]+(i%2==0 ? -1 : 1)*(gap==0 ? 7 : gap==1 ? 2 : 0);
  letters[i].alpha=gap==0 ? 255 : gap==1 ? 201 : 167;
  letters[i].color=gap==0 ? lit : base;
 
  i++;
 }
}
