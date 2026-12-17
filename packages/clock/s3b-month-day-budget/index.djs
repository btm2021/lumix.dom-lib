// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s3b_month_day_budget_setup(e: el) {
  te = e;

  last = -2;
}
export function s3b_month_day_budget_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_month_day_budget_tick() {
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

  let m = d / 100 % 100; let dy = d % 100;
  let yr = d / 10000;
  if (m < 1 || m > 12 || dy < 1 || yr < 1) { aux = "--"; }
  else {
    let leap = yr % 4 == 0 && (yr % 100 != 0 || yr % 400 == 0);
    let maxd = m == 2 ? (leap ? 29 : 28) : m == 4 || m == 6 || m == 9 || m == 11 ? 30 : 31;
    aux = dy <= maxd ? str(maxd - dy) + " NGAY SAU HOM NAY" : "--";
  }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
