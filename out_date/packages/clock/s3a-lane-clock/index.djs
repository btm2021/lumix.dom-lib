// clock/s3a-lane-clock, A full HH:MM:SS wayfinding clock and a soft alternate lane activity marker.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;

export function s3a_lane_clock_setup(mainv0: el, auxv0: el) {
  MAINV = mainv0;
  AUXV = auxv0;
  LAST = -2;
  s3a_lane_clock_tick();
}
export function s3a_lane_clock_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  MAINV.text = pad(c / 3600, 2) + ":" + pad(c / 60 % 60, 2) + ":" + pad(c % 60, 2);
  AUXV.text = c % 2 == 0 ? "LAN A >" : "< LAN B";
  AUXV.alpha = c % 2 == 0 ? 255 : 206;
}
