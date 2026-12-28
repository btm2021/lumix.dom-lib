// typo/s3f-stacked-score · Stacked Score · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#94baff;
const cold=#eef6ff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s3f_stacked_score_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s3f_stacked_score_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s3f_stacked_score_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let g=abs(i-n/2);let q=E(g,250,120);es[i].x=bx[i]+(i-n/2)*(100-q)/10;es[i].y=by[i]+(100-q)*(i%2==0?4:-4)/100;es[i].alpha=145+q;es[i].color=q<90?hot:cold;
  i++;
 }
}
