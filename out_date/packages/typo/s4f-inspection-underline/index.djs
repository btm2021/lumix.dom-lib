// typo/s4f-inspection-underline · Inspection Underline · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#83f0b9;
const cold=#f0fff4;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_inspection_underline_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_inspection_underline_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_inspection_underline_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let p=(t/11)%170;let q=abs(p-i*137/max(1,n-1));es[i].x=bx[i];es[i].y=by[i];es[i].alpha=clamp(255-q*3,115,255);es[i].color=q<22?hot:cold;
  i++;
 }
}
