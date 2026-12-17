// clock/s4e-passage-sunrise-gate 0.1.0 - Before 06:00 shows time until access; afterward shows elapsed access window.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;
let flag: str(1)="";
export function s4e_passage_sunrise_gate_setup(display: el) {
 te=display;
 previous=-2;
 s4e_passage_sunrise_gate_tick();
}
export function s4e_passage_sunrise_gate_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=c-21600; let a=abs(d); flag=d<0 ? "-" : "+";
 te.text=flag+pad(a/3600,2)+":"+pad(a/60%60,2)+":"+pad(a%60,2);
 te.color=d<0 ? #d9b293 : #cce2b1;
 
}
