// clock/s3f-finish-seconds · Finish Seconds · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;

export function s3f_finish_seconds_setup(e: el) { target=e; last=-2; s3f_finish_seconds_tick(); }
export function s3f_finish_seconds_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text=pad(c/3600,2)+":"+pad(c/60%60,2)+" S"+pad(s,2);
}
