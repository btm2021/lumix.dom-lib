// typo/s4f-carriage-coupler · Carriage Coupler · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#d2a0ff;
const cold=#fcf0ff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_carriage_coupler_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_carriage_coupler_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_carriage_coupler_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(abs(i-n/2),50,115);es[i].x=bx[i]+(i-n/2)*(100-q)/10;es[i].y=by[i];es[i].alpha=125+q;
  i++;
 }
}
