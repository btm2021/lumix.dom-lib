// typo/s4f-switchboard-sync · Switchboard Sync · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#a1cdff;
const cold=#eef9ff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_switchboard_sync_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_switchboard_sync_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_switchboard_sync_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(abs(i-n/2),10,145);es[i].x=bx[i];es[i].y=by[i]+(100-q)*(i%2==0?6:-6)/100;es[i].alpha=120+q;
  i++;
 }
}
