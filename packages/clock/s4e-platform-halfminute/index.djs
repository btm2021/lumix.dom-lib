// clock/s4e-platform-halfminute 0.1.0 - Seconds to the next wall-clock half-minute with a visible zero boundary.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_platform_halfminute_setup(display: el) {
 te=display;
 previous=-2;
 s4e_platform_halfminute_tick();
}
export function s4e_platform_halfminute_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let n=(30-c%30)%30; te.text=pad(n,2)+" s";
 te.color=n<5 ? #f2b883 : #bed8ad;
 
}
