// clock/s4a-dock-batching · A local clock divides the day into numbered 20-minute production batches with a seconds index.
import { clock } from "sys/util";
let TIMEV: el = none;
let SIDEV: el = none;
let AV: el = none;
let BV: el = none;
let LAST = -2;
function sw(a: int, b: int): int {
 return int(sin(fix(a % 360))*b);
}
export function s4a_dock_batching_setup(mainv: el, sidev: el, dota: el, dotb: el) {
 TIMEV=mainv; SIDEV=sidev; AV=dota; BV=dotb; LAST=-2;
 s4a_dock_batching_tick();
}
export function s4a_dock_batching_tick() {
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
 let batch=c/1200+1; AV.x=19+(sec/3)*8; BV.x=14+(batch%11)*15; SIDEV.text="ME "+pad(batch,2)+"  "+pad(c/60%20,2)+":"+pad(sec,2);
}
