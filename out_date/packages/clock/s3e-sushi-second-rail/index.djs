// clock/s3e-sushi-second-rail 0.1.0 - A low-distraction minute-second sign changes color by ten-second segment.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s3e_sushi_second_rail_setup(display: el) {
 te=display;
 previous=-2;
 s3e_sushi_second_rail_tick();
}
export function s3e_sushi_second_rail_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let sec=c%60;
 te.text=pad(c/60%60,2)+" : "+pad(sec,2);
 te.color=sec<10 ? #a4cfc5 : sec<30 ? #e4dba6 : sec<50 ? #e6b597 : #d5d8c6;
 
}
