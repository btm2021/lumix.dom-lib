// clock/s4f-clock-seconds-fence · Clock Seconds Fence · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let phase: str(3)="";
export function s4f_clock_seconds_fence_setup(e: el) { target=e; last=-2; s4f_clock_seconds_fence_tick(); }
export function s4f_clock_seconds_fence_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 phase=" #"+str(s/10+1);
 target.text=pad(c/3600,2)+":"+pad(c/60%60,2)+" "+pad(s,2)+phase;
}
