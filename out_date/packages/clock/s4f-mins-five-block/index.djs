// clock/s4f-mins-five-block · Mins Five Block · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_mins_five_block_setup(e: el) { target=e; last=-2; s4f_mins_five_block_tick(); }
export function s4f_mins_five_block_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="B"+pad(c/300,3)+"+"+pad(c%300,3);
}
