// clock/s4f-yard-time-symbol · Yard Time Symbol · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_yard_time_symbol_setup(e: el) { target=e; last=-2; s4f_yard_time_symbol_tick(); }
export function s4f_yard_time_symbol_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="Y"+pad(c/3600,2)+pad(c/60%60,2)+"-"+pad(s,2);
}
