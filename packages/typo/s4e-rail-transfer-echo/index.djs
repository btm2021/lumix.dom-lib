// typo/s4e-rail-transfer-echo 0.1.0 - A repeatable travel pulse lifts center glyphs and relays alternating colors to the sides.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4390;
let base: color=#a5aff0;
let lit: color=#f1d5ac;
export function s4e_rail_transfer_echo_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_rail_transfer_echo_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_rail_transfer_echo_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let a=(p*2+i*23)%128;
  let lift=a<39 ? (39-a)/7 : a>94 ? (a-94)/9 : 0;
  letters[i].y=yy[i]-lift;
  letters[i].alpha=180+lift*10;
  letters[i].color=a<50 || a>109 ? lit : base;
 
  i++;
 }
}
