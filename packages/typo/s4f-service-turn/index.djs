// typo/s4f-service-turn · Service Turn · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#f5d686;
const cold=#fff8d7;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_service_turn_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_service_turn_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_service_turn_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i,20,93);let z=q-50;es[i].x=bx[i]+(100-q)/10;es[i].y=by[i]-(2500-z*z)/275;es[i].alpha=120+q;
  i++;
 }
}
