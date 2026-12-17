// typo/s4e-guide-post-spacing 0.1.0 - Separate glyphs adopt a diamond-shaped spacing progression while the whole caption holds the central axis.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4120;
let base: color=#9cb9bb;
let lit: color=#dec899;
export function s4e_guide_post_spacing_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_guide_post_spacing_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_guide_post_spacing_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let a=wave(p,64,16); let d=i*2-n+1;
  letters[i].x=xx[i]+d*a/(2*n);
  letters[i].y=yy[i]+abs(d)*(16-a)/17;
  letters[i].color=mix(base,lit,fix(a)/16);
  letters[i].alpha=205+a*2;
 
  i++;
 }
}
