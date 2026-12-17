// clock/s3e-market-next-hour 0.1.0 - A six-character schedule pane counts until the next complete local hour.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_market_next_hour_setup(display: el) {
 te=display;
 previous=-2;
 s3e_market_next_hour_tick();
}
export function s3e_market_next_hour_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let rem=3600-c%3600;
 te.text=pad(rem/60,2)+" : "+pad(rem%60,2);
 te.color=rem<=12 ? #ffa483 : #d5dedf;
 
}
