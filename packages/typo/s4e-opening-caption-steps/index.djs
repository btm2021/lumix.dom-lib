// typo/s4e-opening-caption-steps 0.1.0 - Character blocks open in pairs, pause on a stable title, then step aside before the next cycle.
let letters: el[16];
let xx: int[16];
let yy: int[16];
let n=0;
let t=0;
let period=5750;
let base: color=#cfadb4;
let lit: color=#eec99f;
export function s4e_opening_caption_steps_add(e: el) {
 if (n>=16 || e==none) { return; }
 letters[n]=e; xx[n]=e.x; yy[n]=e.y; n++;
}
export function s4e_opening_caption_steps_setup(baseIn: color,highlight: color,cycle: time) {
 base=baseIn; lit=highlight; period=clamp(int(cycle),1800,10000); t=0;
}
function wave(at: int,span: int,height: int): int {
 return muldiv(span-abs(at%(2*span)-span),height,span);
}
export function s4e_opening_caption_steps_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%period;
 let p=muldiv(t,128,period);
 let i=0;
 while (i<n) {
  let q=clamp((p-i/2*6)*4,0,76);
  let finish=clamp((p-103)*3,0,69);
  letters[i].x=xx[i]+(76-q)/8+(i%2==0 ? finish/8 : -finish/9);
  letters[i].y=yy[i]+(76-q)/17-finish/16;
  letters[i].alpha=146+q+22-finish/2;
  letters[i].color=q>68 ? lit : base;
 
  i++;
 }
}
