// clock/s4e-display-east-relay 0.1.0 - A labeled UTC-to-UTC-plus-seven relay for a card deliberately set to UTC.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_display_east_relay_setup(display: el) {
 te=display;
 previous=-2;
 s4e_display_east_relay_tick();
}
export function s4e_display_east_relay_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let x=(c+25200)%86400; te.text=pad(x/3600,2)+":"+pad(x/60%60,2)+":"+pad(x%60,2);
 te.color=#e1c3b0;
 
}
