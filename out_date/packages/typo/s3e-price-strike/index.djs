// typo/s3e-price-strike 0.1.0 - A moving pair of half-height banks stagger the price into place without replacing it.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=3160;
let base: color=#e7b884;
let lit: color=#fff3c7;
export function s3e_price_strike_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s3e_price_strike_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s3e_price_strike_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let ss=(p+i*19)%128;
  letters[i].y=yy[i]+(ss<27 ? 6-ss/5 : ss>100 ? -(ss-100)/6 : 0);
  letters[i].x=xx[i]+(i%2==0 ? 1 : -1)*(wave(ss,64,8)-4);
  letters[i].color=ss<45 ? lit : base;
 
  i++;
 }
}
