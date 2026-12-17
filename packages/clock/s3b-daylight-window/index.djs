// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_startmin = 360;
let cfg_endmin = 1080;

export function s3b_daylight_window_setup(e: el, startmin: int, endmin: int) {
  te = e;
  cfg_startmin = clamp(startmin, 0, 1438);
  cfg_endmin = clamp(endmin, 1, 1439);
  last = -2;
}
export function s3b_daylight_window_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_daylight_window_tick() {
  let c = clock();
  let d = date();
  if (c == last && d == prevDay) { return; }
  last = c;
  prevDay = d;
  if (c < 0 || c >= 86400) {
    if (te != none) { te.text = "--:--:--"; }
    if (de != none) { de.text = "--"; }
    return;
  }
  valid = pad(c / 3600, 2) + sep + pad(c / 60 % 60, 2) + sep + pad(c % 60, 2);

  let m = c / 60;
  if (cfg_endmin <= cfg_startmin) { aux = "KHOANG SAI"; }
  else if (m >= cfg_startmin && m < cfg_endmin) { aux = "TRONG KHOANG SANG"; }
  else { aux = "NGOAI KHOANG SANG"; }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
