// typo/s3e-paper-hinge 0.1.0 - Alternating hinges pull edge glyphs down and back before the paper rests.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4420;
let base: color=#dc9eaf;
let lit: color=#ffe3bc;
export function s3e_paper_hinge_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_paper_hinge_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_paper_hinge_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let hinge=wave(p,64,16); let side=i<n/2 ? -1 : 1;
  letters[i].y=yy[i]-(i%2==0 ? hinge : hinge/3);
  letters[i].x=xx[i]+side*hinge/3;
  letters[i].alpha=210+(i%2==0 ? hinge*2 : 30);
  letters[i].color=mix(base,lit,fix(hinge)/16);
 
  i++;
 }
}
