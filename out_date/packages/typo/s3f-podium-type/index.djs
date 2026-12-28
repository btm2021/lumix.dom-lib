// typo/s3f-podium-type · Podium Type · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#ffca7a;
const cold=#fff6de;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_podium_type_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_podium_type_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_podium_type_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let f=abs(2*i-(n-1));let q=E(f,0,125);es[i].x=bx[i];es[i].y=by[i]+(100-q)*14/100-(n-f)*q/84;es[i].alpha=120+q;
  i++;
 }
}
