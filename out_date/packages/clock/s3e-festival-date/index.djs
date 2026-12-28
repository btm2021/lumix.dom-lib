// clock/s3e-festival-date 0.1.0 - A clean numerical festival day line includes date and local time with seconds and a blinking separator.
import { clock, date } from "sys/util";
let te: el=none;
let previous=-2;
let sep: str(1)=":";
export function s3e_festival_date_setup(display: el) {
 te=display;
 previous=-2;
 s3e_festival_date_tick();
}
export function s3e_festival_date_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=date(); sep=c%2==0 ? ":" : ".";
 if (d<=0) { te.text="--/-- --:--:--"; return; }
 te.text=pad(d%100,2)+"/"+pad(d/100%100,2)+" "+pad(c/3600,2)+sep+pad(c/60%60,2)+sep+pad(c%60,2);
 te.color=#edcfac;
 
}
