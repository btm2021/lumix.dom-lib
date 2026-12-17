// clock/s4f-one-hour-band · One Hour Band · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_one_hour_band_setup(e: el) { target=e; last=-2; s4f_one_hour_band_tick(); }
export function s4f_one_hour_band_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="M"+pad(c/60%60,2)+" S"+pad(s,2);
}
