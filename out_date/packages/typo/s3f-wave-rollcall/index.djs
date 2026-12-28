// typo/s3f-wave-rollcall · Wave Rollcall · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#bdf175;
const cold=#f6ffe5;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_wave_rollcall_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_wave_rollcall_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_wave_rollcall_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let h=(t/12+i*24)%140;let u=max(0,10-abs(h-70)/7);es[i].x=bx[i];es[i].y=by[i]-u;es[i].alpha=140+u*10;
  i++;
 }
}
