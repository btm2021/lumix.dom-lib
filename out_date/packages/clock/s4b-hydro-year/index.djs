// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_monthbound = 10;

export function s4b_hydro_year_setup(e: el, monthbound: int) {
  te = e;
  cfg_monthbound = clamp(monthbound, 1, 12);
  last = -2;
}
export function s4b_hydro_year_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_hydro_year_tick() {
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

 let yr=d/10000;let m=d/100%100;
 let endy=yr+(m>=cfg_monthbound&&cfg_monthbound>1?1:0);
 aux=yr<1||m<1||m>12?"--":"NAM NUOC "+str(endy);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
