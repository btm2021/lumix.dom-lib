import { epoch } from "sys/clock";
// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s4b_utc_weekday_setup(e: el) {
  te = e;

  last = -2;
}
export function s4b_utc_weekday_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_utc_weekday_tick() {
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

 let e=epoch();
 if(e<0){aux="UTC --";}
 else{
  let w=(e/86400+3)%7;
  aux=w==6?"UTC CN":"UTC THU "+str(w+2);
 }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
