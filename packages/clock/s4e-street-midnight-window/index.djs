// clock/s4e-street-midnight-window 0.1.0 - Time left to the next midnight, in three fields with a silent last-minute color shift.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_street_midnight_window_setup(display: el) {
 te=display;
 previous=-2;
 s4e_street_midnight_window_tick();
}
export function s4e_street_midnight_window_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=86400-c;
 te.text=pad(d/3600,2)+":"+pad(d/60%60,2)+":"+pad(d%60,2);
 te.color=d<60 ? #f6b99a : #c9d6c6;
 
}
