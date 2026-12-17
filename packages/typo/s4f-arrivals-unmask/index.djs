// typo/s4f-arrivals-unmask · Arrivals Unmask · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#8bcfff;
const cold=#f4faff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_arrivals_unmask_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_arrivals_unmask_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_arrivals_unmask_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i,0,145);es[i].x=bx[i];es[i].y=by[i];es[i].alpha=70+q*185/100;
  i++;
 }
}
