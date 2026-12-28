// clock/s4e-quarter-hour-index 0.1.0 - A four-bucket local quarter index paired with the minute and second counters.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_quarter_hour_index_setup(display: el) {
 te=display;
 previous=-2;
 s4e_quarter_hour_index_tick();
}
export function s4e_quarter_hour_index_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let k=1+(c/900)%4;
 te.text="Q"+str(k)+" "+pad(c/60%60,2)+":"+pad(c%60,2);
 te.color=k%2==0 ? #c2d6d5 : #e7d0a5;
 
}
