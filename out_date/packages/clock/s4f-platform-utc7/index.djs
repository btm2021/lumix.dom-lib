// clock/s4f-platform-utc7 · Platform UTC7 · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_platform_utc7_setup(e: el) { target=e; last=-2; s4f_platform_utc7_tick(); }
export function s4f_platform_utc7_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let z=(c+61200)%86400;
 target.text=pad(c/3600,2)+":"+pad(c/60%60,2)+"/"+pad(z/3600,2)+":"+pad(z/60%60,2)+" "+pad(s,2);
}
