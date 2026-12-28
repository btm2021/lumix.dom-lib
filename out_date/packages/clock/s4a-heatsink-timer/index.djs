// clock/s4a-heatsink-timer · An industrial heatsink face gives the minute remainder and a moving shutter between cooling ribs.
import { clock } from "sys/util";
let TIMEV: el = none;
let SIDEV: el = none;
let AV: el = none;
let BV: el = none;
let LAST = -2;
function sw(a: int, b: int): int {
 return int(sin(fix(a % 360))*b);
}
export function s4a_heatsink_timer_setup(mainv: el, sidev: el, dota: el, dotb: el) {
 TIMEV=mainv; SIDEV=sidev; AV=dota; BV=dotb; LAST=-2;
 s4a_heatsink_timer_tick();
}
export function s4a_heatsink_timer_tick() {
 let c = clock();
 if (c == LAST || TIMEV == none || SIDEV == none || AV == none || BV == none) { return; }
 LAST = c;
 if (c < 0 || c >= 86400) {
  TIMEV.text = "--:--:--"; SIDEV.text = "--"; AV.alpha=0; BV.alpha=0;
  return;
 }
 AV.alpha=255; BV.alpha=255;
 let sec=c%60;
 TIMEV.text=pad(c/3600,2)+":"+pad(c/60%60,2)+":"+pad(sec,2);
 AV.x=13+sec*165/59; BV.x=179-(sec*165/59); SIDEV.text="CON "+pad(60-sec,2)+" GIAY";
}
