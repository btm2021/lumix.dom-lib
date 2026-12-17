// clock/s4e-market-next-even-minute 0.1.0 - Countdown to the next even local minute for time-slot instructions.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_market_next_even_minute_setup(display: el) {
 te=display;
 previous=-2;
 s4e_market_next_even_minute_tick();
}
export function s4e_market_next_even_minute_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let n=120-c%120; te.text=pad(n/60,1)+":"+pad(n%60,2);
 te.color=n>60 ? #c2d5b4 : #e1cd9f;
 
}
