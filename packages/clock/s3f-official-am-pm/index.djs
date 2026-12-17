// clock/s3f-official-am-pm · Official AM PM · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;
let suffix: str(3) = "";
export function s3f_official_am_pm_setup(e: el) { target=e; last=-2; s3f_official_am_pm_tick(); }
export function s3f_official_am_pm_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let h=c/3600%12; if(h==0){h=12;} suffix=c/3600<12?" AM":" PM";
 target.text=pad(h,2)+":"+pad(c/60%60,2)+":"+pad(s,2)+suffix;
}
