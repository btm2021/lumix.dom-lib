// clock/s3e-night-market-12h 0.1.0 - The night-market label uses a 12-hour display and a separate AM-PM state.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;
let ap: str(3)="";
export function s3e_night_market_12h_setup(display: el) {
 te=display;
 previous=-2;
 s3e_night_market_12h_tick();
}
export function s3e_night_market_12h_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let h=c/3600%12; if (h==0) { h=12; }
 ap=c<43200 ? " AM" : " PM";
 te.text=pad(h,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2)+ap;
 te.color=c%2==0 ? #e9b7ce : #edd2b1;
 
}
