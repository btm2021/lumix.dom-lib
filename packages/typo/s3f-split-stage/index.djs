// typo/s3f-split-stage · Split Stage · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#cca1ff;
const cold=#f8edff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_split_stage_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_split_stage_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_split_stage_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i,25,125);let s=i<n/2?-1:1;es[i].x=bx[i];es[i].y=by[i]+s*(100-q)*18/100;es[i].alpha=100+q;
  i++;
 }
}
