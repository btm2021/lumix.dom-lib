// typo/s4e-meter-elevator-pair 0.1.0 - Numbers in a floor label rise against a restrained moving prefix with two distinct pacing rules.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4660;
let base: color=#a7afcd;
let lit: color=#e7c5a8;
export function s4e_meter_elevator_pair_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_meter_elevator_pair_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_meter_elevator_pair_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=wave(p+(n-i)*17,64,20);
  let isNum=i==n-1;
  letters[i].y=yy[i]+(isNum ? 7-q*2/3 : q/7);
  letters[i].x=xx[i]+(isNum ? q/4 : -q/10);
  letters[i].alpha=isNum ? 255 : 200+q;
  letters[i].color=isNum ? lit : base;
 
  i++;
 }
}
