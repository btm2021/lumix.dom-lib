// typo/s3f-tackle-swap · Tackle Swap · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#ff94ae;
const cold=#fff2f5;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_tackle_swap_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_tackle_swap_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_tackle_swap_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let y=(t/11)%160;let q=y<80?y:160-y;let m=i%2==0?1:-1;es[i].x=bx[i]+m*(40-q)/16;es[i].y=by[i]+m*q/8;es[i].alpha=210+(i%2==0?q/2:40-q/2);
  i++;
 }
}
