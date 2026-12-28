// typo/s4e-kiosk-tally 0.1.0 - Small glyph groups gain emphasis after a position cue and drift two pixels to keep their index rhythm.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3600;
let base: color=#bc9eba;
let lit: color=#e8be9a;
export function s4e_kiosk_tally_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_kiosk_tally_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_kiosk_tally_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let group=i/2; let q=(p+group*23)%128;
  letters[i].x=xx[i]+(q/19)%3;
  letters[i].y=yy[i]+(i==n-1 ? wave(q,64,11)-5 : q<31 ? 2 : 0);
  letters[i].color=i==n-1 || q<30 ? lit : base;
  letters[i].alpha=220+q/4;
 
  i++;
 }
}
