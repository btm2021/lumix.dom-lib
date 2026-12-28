// typo/s4e-flap-ribbon-stops 0.1.0 - Letter positions hold when a moving narrow flip front passes a station label.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4340;
let base: color=#b5b3ae;
let lit: color=#d8b57e;
export function s4e_flap_ribbon_stops_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_flap_ribbon_stops_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_flap_ribbon_stops_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let travel=p*(n+2)/128-1;
  let proximity=abs(travel-i);
  letters[i].y=yy[i]+(proximity==0 ? 8 : proximity==1 ? -2 : 0);
  letters[i].alpha=proximity==0 ? 142 : proximity==1 ? 228 : 250;
  letters[i].color=travel>=i ? lit : base;
 
  i++;
 }
}
