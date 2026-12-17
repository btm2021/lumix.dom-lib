// typo/s4f-tool-exchange · Tool Exchange · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#bc9fea;
const cold=#fff3ff;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_tool_exchange_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_tool_exchange_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_tool_exchange_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let q=E(i%2,180,260);let g=i%2==0?-1:1;es[i].x=bx[i]+g*(100-q)/13;es[i].y=by[i]+g*(100-q)/10;es[i].alpha=130+q;
  i++;
 }
}
