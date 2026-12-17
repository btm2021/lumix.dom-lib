// clock/s3a-quarter-bell, A terminal time display with a live countdown to the next quarter hour.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_quarter_bell_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_quarter_bell_tick();
}
export function s3a_quarter_bell_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let remain = 900 - c % 900;
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2);
  AUXV.text = "CON " + pad(remain / 60, 2) + ":" + pad(remain % 60, 2);
  AUXV.color = remain < 16 ? #ffab6c : #b4ded7;
}
