// typo/s4f-clearance-highline · Clearance Highline · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#ffd095;
const cold=#fff3db;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_clearance_highline_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_clearance_highline_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_clearance_highline_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let h=(t/11+i*29)%200;let d=max(0,11-abs(h-90)/8);es[i].x=bx[i];es[i].y=by[i]-d;es[i].alpha=143+d*9;
  i++;
 }
}
