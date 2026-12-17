// clock/s3e-rice-lunch-window 0.1.0 - Before lunch the sign counts to 11:00; after it shows elapsed lunch service.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;
let mark: str(1)="";
export function s3e_rice_lunch_window_setup(display: el) {
 te=display;
 previous=-2;
 s3e_rice_lunch_window_tick();
}
export function s3e_rice_lunch_window_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let offset=c-39600;
 mark=offset<0 ? "-" : "+";
 let amount=abs(offset);
 te.text=mark+pad(amount/3600,2)+":"+pad(amount/60%60,2)+":"+pad(amount%60,2);
 te.color=offset<0 ? #e6c093 : #d4dfa1;
 
}
