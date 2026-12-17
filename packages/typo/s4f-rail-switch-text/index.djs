// typo/s4f-rail-switch-text · Rail Switch Text · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#e3a8db;
const cold=#fff3fc;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_rail_switch_text_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_rail_switch_text_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_rail_switch_text_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let a=(t/12+i*33)%184;let q=abs(92-a);es[i].x=bx[i]+(a<92?-1:1)*max(0,8-q/11);es[i].y=by[i]-q/17;es[i].alpha=155+q;
  i++;
 }
}
