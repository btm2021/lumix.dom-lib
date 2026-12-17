// typo/s3f-route-run · Route Run · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#adbcff;
const cold=#ffffff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_route_run_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_route_run_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_route_run_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let a=(t/12+i*14)%160;let z=a<80?a:160-a;es[i].x=bx[i]+z/11-3;es[i].y=by[i]-max(0,8-abs(z-38)/5);es[i].alpha=153+z;
  i++;
 }
}
