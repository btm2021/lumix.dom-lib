// clock/s4e-arrival-five-after 0.1.0 - A recurring countdown for a service window located at minute 05 of the clock hour.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_arrival_five_after_setup(display: el) {
 te=display;
 previous=-2;
 s4e_arrival_five_after_tick();
}
export function s4e_arrival_five_after_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=(3900-c%3600)%3600; te.text=pad(d/60,2)+":"+pad(d%60,2);
 te.color=d<45 ? #efbc90 : #c5dfcb;
 
}
