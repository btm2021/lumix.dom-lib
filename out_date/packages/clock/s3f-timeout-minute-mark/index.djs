// clock/s3f-timeout-minute-mark · Timeout Minute Mark · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;
let bars: str(5) = "";
export function s3f_timeout_minute_mark_setup(e: el) { target=e; last=-2; s3f_timeout_minute_mark_tick(); }
export function s3f_timeout_minute_mark_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 bars=s<15?" -":(s<30?" --":(s<45?" ---":" ----"));
 target.text=pad(c/60%60,2)+":"+pad(s,2)+bars;
}
