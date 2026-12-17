// clock/s3a-station-seconds, A station time board separates local HH:MM from a large running seconds cell.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_station_seconds_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_station_seconds_tick();
}
export function s3a_station_seconds_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2);
  AUXV.text = pad(c % 60, 2) + " GIAY";
  AUXV.color = c % 10 == 0 ? #ffe0a0 : #7ed6d4;
}
