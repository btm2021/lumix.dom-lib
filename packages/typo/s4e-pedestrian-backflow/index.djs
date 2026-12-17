// typo/s4e-pedestrian-backflow 0.1.0 - Opposing lanes draw the halves of a word away in separate phases and return without overlap.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=4940;
let base: color=#9cb8c6;
let lit: color=#f0d390;
export function s4e_pedestrian_backflow_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_pedestrian_backflow_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_pedestrian_backflow_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let rank=abs(2*i-n+1);
  let q=i<n/2 ? wave(p,64,14) : wave(127-p+29,64,14);
  letters[i].x=xx[i]+(i<n/2 ? -q : q)*rank/13;
  letters[i].y=yy[i]+(i%2==0 ? 1 : -1)*q/5+(p+3*i)/17-3;
  letters[i].color=mix(base,lit,fix(q)/14);
 
  i++;
 }
}
