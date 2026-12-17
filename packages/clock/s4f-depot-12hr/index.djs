// clock/s4f-depot-12hr · Depot 12hr · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let suffix: str(1)="";
export function s4f_depot_12hr_setup(e: el) { target=e; last=-2; s4f_depot_12hr_tick(); }
export function s4f_depot_12hr_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let h=c/3600%12; if(h==0){h=12;} suffix=c/3600<12?"A":"P";
 target.text=pad(h,2)+":"+pad(c/60%60,2)+":"+pad(s,2)+" "+suffix;
}
