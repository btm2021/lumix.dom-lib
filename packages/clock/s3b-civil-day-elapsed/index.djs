// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s3b_civil_day_elapsed_setup(e: el) {
  te = e;

  last = -2;
}
export function s3b_civil_day_elapsed_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_civil_day_elapsed_tick() {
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

  aux = str(muldiv(c, 1000, 86400)) + "/1000 NGAY";

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
