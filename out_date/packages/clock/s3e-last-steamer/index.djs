// clock/s3e-last-steamer 0.1.0 - A numeric countdown crosses a warm color threshold near the next quarter-hour.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_last_steamer_setup(display: el) {
 te=display;
 previous=-2;
 s3e_last_steamer_tick();
}
export function s3e_last_steamer_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let q=(900-c%900)%900;
 te.text=pad(q/60,2)+"m "+pad(q%60,2)+"s";
 te.color=q<=60 ? #f09a68 : #f2d5a3;
 
}
