// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s3b_nautical_watches_setup(e: el) {
  te = e;

  last = -2;
}
export function s3b_nautical_watches_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_nautical_watches_tick() {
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

  let h = c / 3600;
  if (h < 4) { aux = "CA 00-04"; }
  else if (h < 8) { aux = "CA 04-08"; }
  else if (h < 12) { aux = "CA 08-12"; }
  else if (h < 16) { aux = "CA 12-16"; }
  else if (h < 18) { aux = "CA 16-18"; }
  else if (h < 20) { aux = "CA 18-20"; }
  else { aux = "CA 20-24"; }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
