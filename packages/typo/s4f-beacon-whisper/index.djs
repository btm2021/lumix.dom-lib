// typo/s4f-beacon-whisper · Beacon Whisper · bounded glyph motion, no string replacement
let es: el[12];
let bx: int[12];
let by: int[12];
let n=0;
let t=0;
let beat=4200;
const hot=#ffb9bb;
const cold=#fff1f3;
function E(i: int, j: int, delay: int): int {
 return clamp(((t-j-i*delay)%beat)*100/700,0,100);
}
export function s4f_beacon_whisper_add(e: el) {
 if(n>=12) {return;}
 es[n]=e; bx[n]=e.x; by[n]=e.y; n++;
}
export function s4f_beacon_whisper_setup(period: time) {
 beat=clamp(int(period),2400,12000); t=0;
}
export function s4f_beacon_whisper_step(dt: time) {
 t=(t+clamp(int(dt),0,100))%beat;
 let i=0;
 while(i<n) {
  let t0=(t/14+i*21)%148;let q=max(0,70-abs(t0-74));es[i].x=bx[i];es[i].y=by[i]-q/13;es[i].alpha=140+q;es[i].color=q>54?hot:cold;
  i++;
 }
}
