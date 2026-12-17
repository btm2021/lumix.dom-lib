// clock/s4f-waypoint-seconds · Waypoint Seconds · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;
let mark: str(1)="";
export function s4f_waypoint_seconds_setup(e: el) { target=e; last=-2; s4f_waypoint_seconds_tick(); }
export function s4f_waypoint_seconds_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 mark=s%2==0?"*":"-";
 target.text=mark+" "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(s,2);
}
