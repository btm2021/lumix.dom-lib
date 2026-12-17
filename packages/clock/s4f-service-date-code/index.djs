// clock/s4f-service-date-code · Service Date Code · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let ds: str(5)="";
export function s4f_service_date_code_setup(e: el) { target=e; last=-2; s4f_service_date_code_tick(); }
export function s4f_service_date_code_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let d=date();ds=d>0?pad(d%100,2)+"/"+pad(d/100%100,2):"--/--";
 target.text=ds+" "+pad(c/60%60,2)+":"+pad(s,2);
}
