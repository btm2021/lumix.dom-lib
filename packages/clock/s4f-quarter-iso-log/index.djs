// clock/s4f-quarter-iso-log · Quarter ISO Log · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_quarter_iso_log_setup(e: el) { target=e; last=-2; s4f_quarter_iso_log_tick(); }
export function s4f_quarter_iso_log_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="Q"+str(c/900%4+1)+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(s,2);
}
