// clock/s4e-night-grille-close 0.1.0 - Daily countdown to 22:00 with a closed-state clock after the boundary.
import { clock } from "sys/util";
let te: el=none;
let previous=-2;

export function s4e_night_grille_close_setup(display: el) {
 te=display;
 previous=-2;
 s4e_night_grille_close_tick();
}
export function s4e_night_grille_close_tick() {
 if (te==none) { return; }
 let c=clock();
 if (previous==c) { return; }
 previous=c;
 if (c<0) { te.text="--:--"; te.color=#a7a4aa; return; }
 let d=79200-c;
 if (d<=0) { te.text="X "+pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(c%60,2); return; }
 te.text=pad(d/3600,2)+":"+pad(d/60%60,2)+":"+pad(d%60,2);
 te.color=d<3600 ? #f2b292 : #e1d5a9;
 
}
