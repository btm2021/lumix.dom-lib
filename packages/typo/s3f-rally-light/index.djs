// typo/s3f-rally-light · Rally Light · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#80e2ed;
const cold=#e8fcff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_rally_light_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_rally_light_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_rally_light_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let m=(t/11)%200;let p=m<100?m:200-m;let d=abs(p-i*100/max(1,n-1));es[i].x=bx[i];es[i].y=by[i];es[i].alpha=clamp(255-d*3,95,255);es[i].color=d<28?hot:cold;
  i++;
 }
}
