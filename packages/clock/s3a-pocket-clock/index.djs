// clock/s3a-pocket-clock, Minimal twelve-hour local clock with separate AM/PM and seconds labels.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_pocket_clock_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_pocket_clock_tick();
}
export function s3a_pocket_clock_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let h0 = c / 3600 % 12;
  let h1 = h0 == 0 ? 12 : h0;
  MAINV.text = pad(h1, 2) + ":" + pad(c / 60 % 60, 2);
  AUXV.text = (c < 43200 ? "AM " : "PM ") + pad(c % 60, 2);
}
