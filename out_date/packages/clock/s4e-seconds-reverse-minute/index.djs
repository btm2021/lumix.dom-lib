// clock/s4e-seconds-reverse-minute 0.1.0 - An inverted seconds dial prints the remainder of the current minute beside local hour.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_seconds_reverse_minute_setup(display: el) {
 te=display;
 previous=-2;
 s4e_seconds_reverse_minute_tick();
}
export function s4e_seconds_reverse_minute_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=59-c%60; te.text=pad(c/3600,2)+"H."+pad(d,2)+"S";
 te.color=d<15 ? #e4ab96 : #dfd5b5;
 
}
