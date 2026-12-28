// typo/s4f-outage-notch · Outage Notch · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#f4a6d9;
const cold=#ffeffb;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_outage_notch_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_outage_notch_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_outage_notch_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let a=(t/13)%195;let q=abs(a-i*120/max(1,n-1));es[i].x=bx[i];es[i].y=by[i];es[i].alpha=q<20?122+q*4:245;
  i++;
 }
}
