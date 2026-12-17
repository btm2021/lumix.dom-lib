// clock/s4f-month-day-rail · Month Day Rail · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_month_day_rail_setup(e: el) { target=e; last=-2; s4f_month_day_rail_tick(); }
export function s4f_month_day_rail_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let d=max(0,date());
 target.text=pad(d/100%100,2)+"/"+pad(d%100,2)+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(s,2);
}
