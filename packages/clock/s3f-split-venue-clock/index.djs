// clock/s3f-split-venue-clock · Split Venue Clock · reads the native firmware wall clock
import { clock } from "sys/util";
let target: el = none;
let last=-2;

export function s3f_split_venue_clock_setup(e: el) { target=e; last=-2; s3f_split_venue_clock_tick(); }
export function s3f_split_venue_clock_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 let z=(c+7200)%86400;
 target.text=pad(c/3600,2)+":"+pad(c/60%60,2)+"/"+pad(z/3600,2)+":"+pad(z/60%60,2)+" "+pad(s,2);
}
