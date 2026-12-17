// clock/s3e-tea-hold 0.1.0 - Countdown to the next ten-minute tea slot aligns to the supplied local time.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_tea_hold_setup(display: el) {
 te=display;
 previous=-2;
 s3e_tea_hold_tick();
}
export function s3e_tea_hold_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let rem=(600-c%600)%600;
 te.text=pad(rem/60,2)+":"+pad(rem%60,2);
 te.color=rem<=15 ? #f3b07c : #c5e7c9;
 
}
