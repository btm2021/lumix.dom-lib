// typo/s3f-goal-call · Goal Call · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#75efa7;
const cold=#e9fff4;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_goal_call_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_goal_call_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_goal_call_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i,150,65);let u=(t%850)/7;let d=max(0,9-abs(u-60)/7);es[i].x=bx[i]+(i-n/2)*(100-q)/12;es[i].y=by[i]-d;es[i].alpha=115+q;
  i++;
 }
}
