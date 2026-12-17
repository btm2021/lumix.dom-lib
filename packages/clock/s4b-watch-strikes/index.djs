// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_firsthour = 0;

export function s4b_watch_strikes_setup(e: el, firsthour: int) {
  te = e;
  cfg_firsthour = clamp(firsthour, 0, 23);
  last = -2;
}
export function s4b_watch_strikes_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_watch_strikes_tick() {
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

 let r=(c+86400-cfg_firsthour*3600)%14400;
 let q=r/1800;
 aux="CHUONG "+str(q==0?8:q);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
