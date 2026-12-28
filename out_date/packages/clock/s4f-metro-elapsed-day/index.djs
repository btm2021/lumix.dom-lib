// clock/s4f-metro-elapsed-day · Metro Elapsed Day · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_metro_elapsed_day_setup(e: el) { target=e; last=-2; s4f_metro_elapsed_day_tick(); }
export function s4f_metro_elapsed_day_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="MET "+pad(c,5);
}
