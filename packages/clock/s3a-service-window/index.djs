// clock/s3a-service-window, Local clock with a live countdown to the next regular service-window boundary.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;
let WINDOW = 5;

export function s3a_service_window_setup(mainv0: el, auxv0: el, windowv: int) {
  MAINV = mainv0;
  AUXV = auxv0;
  WINDOW = clamp(windowv, 1, 30);
  LAST = -2;
  s3a_service_window_tick();
}
export function s3a_service_window_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let remain = WINDOW * 60 - c % (WINDOW * 60);
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2) + ":" + pad(c % 60, 2);
  AUXV.text = "CON " + pad(remain / 60, 2) + ":" + pad(remain % 60, 2);
  AUXV.color = remain % 2 == 0 ? #b7ded7 : #a5cec7;
}
