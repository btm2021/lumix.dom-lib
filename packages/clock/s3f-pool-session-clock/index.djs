// clock/s3f-pool-session-clock · Pool Session Clock · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;

export function s3f_pool_session_clock_setup(e: el) { target=e; last=-2; s3f_pool_session_clock_tick(); }
export function s3f_pool_session_clock_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text=pad(c/3600,2)+"H "+pad(c/60%60,2)+"M "+pad(s,2);
}
