// typo/s3f-throw-entry · Throw Entry · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#ffbc73;
const cold=#fff6e5;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_throw_entry_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_throw_entry_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_throw_entry_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i,0,140);let u=q-50;es[i].x=bx[i]+(100-q)*13/100;es[i].y=by[i]-max(0,2500-u*u)/260;es[i].alpha=125+q;
  i++;
 }
}
