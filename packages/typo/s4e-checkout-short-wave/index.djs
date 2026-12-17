// typo/s4e-checkout-short-wave 0.1.0 - A short flowing group change travels behind a readable cashier caption without changing the text.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3910;
let base: color=#b0afc3;
let lit: color=#f1bf85;
export function s4e_checkout_short_wave_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_checkout_short_wave_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_checkout_short_wave_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=(p+(n-i)*19)%128;
  let w=wave(q,64,12);
  letters[i].y=yy[i]+w/2-3;
  letters[i].x=xx[i]+(i%3-1)*w/5;
  letters[i].alpha=210+(q/8)*2;
  letters[i].color=w>=9 ? lit : base;
 
  i++;
 }
}
