// clock/s4e-pickup-slot-90 0.1.0 - A 90-second wall-clock slot timer with a convention of a zero boundary.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_pickup_slot_90_setup(display: el) {
 te=display;
 previous=-2;
 s4e_pickup_slot_90_tick();
}
export function s4e_pickup_slot_90_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let t=(90-c%90)%90; te.text=pad(t/60,1)+":"+pad(t%60,2);
 te.color=t<12 ? #ef9a85 : #e1d6aa;
 
}
