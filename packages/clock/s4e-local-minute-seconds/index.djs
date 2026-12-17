// clock/s4e-local-minute-seconds 0.1.0 - A counter prints the number of local elapsed seconds since midnight.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_local_minute_seconds_setup(display: el) {
 te=display;
 previous=-2;
 s4e_local_minute_seconds_tick();
}
export function s4e_local_minute_seconds_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 te.text=pad(c,5)+" s";
 te.color=c%2==0 ? #c3e0d3 : #d6d9ab;
 
}
