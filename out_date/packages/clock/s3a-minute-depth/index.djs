// clock/s3a-minute-depth, Local time with a six-step minute progress strip and numeric seconds.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_minute_depth_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_minute_depth_tick();
}
export function s3a_minute_depth_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let sec = c % 60;
  let donev = sec / 10;
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2);
  AUXV.text = sub("######", 0, donev) + sub("......", 0, 6 - donev) + " " + pad(sec, 2);
}
