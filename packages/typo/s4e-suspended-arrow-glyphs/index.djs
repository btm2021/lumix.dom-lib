// typo/s4e-suspended-arrow-glyphs 0.1.0 - Alternating glyphs hang from short delayed intervals and share a stable direction label.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4820;
let base: color=#88b5be;
let lit: color=#f4c89d;
export function s4e_suspended_arrow_glyphs_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_suspended_arrow_glyphs_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_suspended_arrow_glyphs_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=wave(p+(i/2)*27,64,17);
  let k=i%2==0 ? (q-8)/2 : (8-q)/3;
  letters[i].y=yy[i]+k;
  letters[i].x=xx[i]+(q+i)%5-2;
  letters[i].alpha=185+min(70,q*4);
  letters[i].color=k<0 ? lit : base;
 
  i++;
 }
}
