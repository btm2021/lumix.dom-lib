// clock/s3e-weekend-service 0.1.0 - Weekday translation combines with a local service clock and a weekend tint.
import { clock, weekday } from "sys/util";
let te: el=none;
let previous=-2;
let stamp: str(2)="";
export function s3e_weekend_service_setup(display: el) {
 te=display;
 previous=-2;
 s3e_weekend_service_tick();
}
export function s3e_weekend_service_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let dw=weekday(); stamp=dw==6 ? "CN" : dw>=0 && dw<6 ? "T"+str(dw+2) : "--";
 te.text=stamp+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2);
 te.color=dw>=5 ? #edbc9c : #d9bee2;
 
}
