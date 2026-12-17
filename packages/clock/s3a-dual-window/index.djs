// clock/s3a-dual-window, A split-view clock compares HH:MM in the main window and minutes-seconds below.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_dual_window_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_dual_window_tick();
}
export function s3a_dual_window_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let minv = c / 60 % 60;
  let sec = c % 60;
  MAINV.text = pad(c / 3600, 2) + ":" + pad(minv, 2);
  AUXV.text = pad(minv, 2) + "m " + pad(sec, 2) + "s #" + str(c / 43200 + 1);
}
