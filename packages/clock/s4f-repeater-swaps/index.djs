// clock/s4f-repeater-swaps · Repeater Swaps · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let state: str(3)="";
export function s4f_repeater_swaps_setup(e: el) { target=e; last=-2; s4f_repeater_swaps_tick(); }
export function s4f_repeater_swaps_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 state=s%2==0?"ON":"OFF";
 target.text=state+" "+pad(c/3600,2)+"."+pad(c/60%60,2)+"."+pad(s,2);
}
