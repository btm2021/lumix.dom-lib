// clock/s4a-batch-check · A local HH:MM:SS clock prints a compact weighted checksum and an active batch marker.
import { clock } from "sys/util";
let TIMEV: el = none;
let SIDEV: el = none;
let AV: el = none;
let BV: el = none;
let LAST = -2;
function sw(a: int, b: int): int {
 return int(sin(fix(a % 360))*b);
}
export function s4a_batch_check_setup(mainv: el, sidev: el, dota: el, dotb: el) {
 TIMEV=mainv; SIDEV=sidev; AV=dota; BV=dotb; LAST=-2;
 s4a_batch_check_tick();
}
export function s4a_batch_check_tick() {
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
 let keyv=(c/3600*7+(c/60%60)*3+sec)%100; AV.x=27+keyv*133/99; BV.alpha=keyv%10<5 ? 255 : 120; SIDEV.text="KIEM "+pad(keyv,2);
}
