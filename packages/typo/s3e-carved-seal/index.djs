// typo/s3e-carved-seal 0.1.0 - Each glyph presses down at an offset and settles as if stamped onto dark paper.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3890;
let base: color=#c5796a;
let lit: color=#ffe1a2;
export function s3e_carved_seal_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_carved_seal_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_carved_seal_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let press=clamp(p-(n-1-i)*9,0,127); let ydir=press<35 ? 9-press/4 : press<47 ? -(press-35)/4 : 0;
  letters[i].y=yy[i]+ydir;
  letters[i].alpha=190+min(65,press*3);
  letters[i].color=press>=35 && press<47 ? lit : base;
 
  i++;
 }
}
