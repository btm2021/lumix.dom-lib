// typo/s4f-switchback-digits · Switchback Digits · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#91bcff;
const cold=#eef5ff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_switchback_digits_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_switchback_digits_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_switchback_digits_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let h=(t/13+i*25)%184;let a=abs(h-92);let d=(a<50?48-a:0)/8;es[i].x=bx[i]+(i%2==0?d:-d);es[i].y=by[i]+(i%2==0?-d:d);es[i].alpha=170+d*12;
  i++;
 }
}
