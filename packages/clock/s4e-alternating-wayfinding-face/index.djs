// clock/s4e-alternating-wayfinding-face 0.1.0 - Alternates a short local-time label with a directional cue while preserving live seconds.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_alternating_wayfinding_face_setup(display: el) {
 te=display;
 previous=-2;
 s4e_alternating_wayfinding_face_tick();
}
export function s4e_alternating_wayfinding_face_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let n=c%12;
 if (n<6) {
  te.text=pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2);
  te.color=#dce4b7;
 } else {
  te.text="A > "+pad(c%60,2);
  te.color=#e5b6a0;
 }
 
}
