// typo/s4f-ready-light-march · Ready Light March · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#9cebc3;
const cold=#effff7;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_ready_light_march_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_ready_light_march_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_ready_light_march_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let a=(t/17+i*31)%168;let d=max(0,8-abs(a-77)/8);es[i].x=bx[i]+d/3;es[i].y=by[i]-d;es[i].alpha=151+d*11;
  i++;
 }
}
