// clock/s3f-broadcast-civil · Broadcast Civil · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;
let sep: str(1) = ":";
export function s3f_broadcast_civil_setup(e: el) { target=e; last=-2; s3f_broadcast_civil_tick(); }
export function s3f_broadcast_civil_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 sep=s%2==0?":":".";
 target.text="LT "+pad(c/3600,2)+sep+pad(c/60%60,2)+sep+pad(s,2);
}
