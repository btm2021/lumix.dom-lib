// typo/s4e-shopfront-door-hold 0.1.0 - A narrow low arc gathers the caption until door shutters stop moving.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=5170;
let base: color=#d3a4b7;
let lit: color=#f4cd9c;
export function s4e_shopfront_door_hold_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_shopfront_door_hold_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_shopfront_door_hold_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=clamp(wave(p,64,27)-8,0,19);
  let d=abs(i*2-n+1);
  letters[i].y=yy[i]+q*d/15-((p+i*17)%128)/30;
  letters[i].x=xx[i]+(i<n/2 ? q/5 : -q/5);
  letters[i].alpha=210+q;
  letters[i].color=d<3 ? lit : base;
 
  i++;
 }
}
