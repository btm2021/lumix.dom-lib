// clock/s3e-counter-elapsed 0.1.0 - Shows elapsed service time after a hard opening hour without wrapping past midnight.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_counter_elapsed_setup(display: el) {
 te=display;
 previous=-2;
 s3e_counter_elapsed_tick();
}
export function s3e_counter_elapsed_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 if (c<28800) { te.text="CHO MO"; te.color=#aaa398; return; }
 let sinceOpen=c-28800; 
 te.text="+"+pad(sinceOpen/3600,2)+":"+pad(sinceOpen/60%60,2)+":"+pad(sinceOpen%60,2);
 te.color=#dee8b2;
 
}
