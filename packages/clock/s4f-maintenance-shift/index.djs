// clock/s4f-maintenance-shift · Maintenance Shift · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let shift: str(1)="";
export function s4f_maintenance_shift_setup(e: el) { target=e; last=-2; s4f_maintenance_shift_tick(); }
export function s4f_maintenance_shift_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 shift=c/3600<6?"N":(c/3600<14?"A":(c/3600<22?"B":"N"));
 target.text=shift+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(s,2);
}
