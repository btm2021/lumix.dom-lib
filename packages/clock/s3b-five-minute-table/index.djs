// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s3b_five_minute_table_setup(e: el) {
  te = e;

  last = -2;
}
export function s3b_five_minute_table_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_five_minute_table_tick() {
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

  let openMin = c / 300 % 12 * 5;
  aux = "PHUT " + pad(openMin, 2) + "-" + pad(openMin + 4, 2);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
