// clock/s3f-arena-seconds-id · Arena Seconds Id · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;

export function s3f_arena_seconds_id_setup(e: el) { target=e; last=-2; s3f_arena_seconds_id_tick(); }
export function s3f_arena_seconds_id_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="D"+pad(c,5)+" / "+pad(s,2);
}
