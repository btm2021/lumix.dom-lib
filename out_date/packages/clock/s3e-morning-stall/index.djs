// clock/s3e-morning-stall 0.1.0 - A dark time board highlights the morning stall opening window after 08:00.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_morning_stall_setup(display: el) {
 te=display;
 previous=-2;
 s3e_morning_stall_tick();
}
export function s3e_morning_stall_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 te.text=pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2);
 te.color=c>=28800 && c<39600 ? #f3e1b0 : #c8cab2;
 
}
