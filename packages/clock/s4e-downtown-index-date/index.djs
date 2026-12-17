// clock/s4e-downtown-index-date 0.1.0 - Local YYYY-MM-DD date with a seconds index that updates without inventing calendar data.
import { clock, date } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_downtown_index_date_setup(display: el) {
 te=display;
 previous=-2;
 s4e_downtown_index_date_tick();
}
export function s4e_downtown_index_date_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=date();
 if (d<=0) { te.text="---- --"; return; }
 te.text=str(d/10000)+"-"+pad(d/100%100,2)+"-"+pad(d%100,2)+" "+pad(c%60,2);
 te.color=c%3==0 ? #e8cfb4 : #c5d5c3;
 
}
