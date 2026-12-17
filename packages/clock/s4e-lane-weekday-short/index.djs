// clock/s4e-lane-weekday-short 0.1.0 - A numeric weekday marker follows the system Monday-zero convention and carries real seconds.
import { clock, weekday } from "sys/util";
let te: el=none;
let previous=-2;
let row: str(2)="";
export function s4e_lane_weekday_short_setup(display: el) {
 te=display;
 previous=-2;
 s4e_lane_weekday_short_tick();
}
export function s4e_lane_weekday_short_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=weekday(); row=d<0 ? "--" : d==6 ? "CN" : "T"+str(d+2);
 te.text=row+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2);
 te.color=d>=5 ? #e4bfa8 : #c4cedf;
 
}
