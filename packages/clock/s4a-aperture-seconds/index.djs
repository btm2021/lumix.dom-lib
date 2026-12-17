// clock/s4a-aperture-seconds · The active aperture index crosses two opposed housing curtains on real elapsed seconds.
import { clock } from "sys/util";
let TIMEV: el = none;
let SIDEV: el = none;
let AV: el = none;
let BV: el = none;
let LAST = -2;
function sw(a: int, b: int): int {
 return int(sin(fix(a % 360))*b);
}
export function s4a_aperture_seconds_setup(mainv: el, sidev: el, dota: el, dotb: el) {
 TIMEV=mainv; SIDEV=sidev; AV=dota; BV=dotb; LAST=-2;
 s4a_aperture_seconds_tick();
}
export function s4a_aperture_seconds_tick() {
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
 let a=30-abs(sec-30); AV.x=17+a*5; BV.x=172-a*5; SIDEV.text="KHAU "+pad(a,2)+"/30";
}
