// typo/s4f-factory-cell-sign · Factory Cell Sign · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#c7f594;
const cold=#f7ffed;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_factory_cell_sign_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_factory_cell_sign_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_factory_cell_sign_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i/2,110,180);es[i].x=bx[i]+(i%2==0?1:-1)*(100-q)/11;es[i].y=by[i];es[i].alpha=115+q;es[i].color=q<74?hot:cold;
  i++;
 }
}
