// clock/s4e-display-night-plus-two 0.1.0 - Adds two hours to device local time and wraps correctly across midnight.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_display_night_plus_two_setup(display: el) {
 te=display;
 previous=-2;
 s4e_display_night_plus_two_tick();
}
export function s4e_display_night_plus_two_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let x=(c+7200)%86400; te.text=pad(x/3600,2)+":"+pad(x/60%60,2)+":"+pad(x%60,2);
 te.color=x>=64800 || x<25200 ? #c8aff5 : #dcc5b5;
 
}
