// clock/s4e-display-west-minus-one 0.1.0 - Shifts the clock one hour backward with a previous-day suffix after midnight.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;
let suffix: str(2)="";
export function s4e_display_west_minus_one_setup(display: el) {
 te=display;
 previous=-2;
 s4e_display_west_minus_one_tick();
}
export function s4e_display_west_minus_one_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let x=(c+82800)%86400; suffix=c<3600 ? " P" : "";
 te.text=pad(x/3600,2)+":"+pad(x/60%60,2)+":"+pad(x%60,2)+suffix;
 te.color=c<3600 ? #d7b8de : #d6d6a8;
 
}
