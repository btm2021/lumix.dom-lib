// clock/s3a-day-turn, Local time with a six-stage shift marker across the 24-hour day and running seconds.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_day_turn_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_day_turn_tick();
}
export function s3a_day_turn_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let shiftv = c / 14400 + 1;
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2);
  AUXV.text = "CA " + str(shiftv) + "/6 " + pad(c % 60, 2);
  MAINV.color = shiftv % 2 == 0 ? #cefbff : #ffe2ac;
}
