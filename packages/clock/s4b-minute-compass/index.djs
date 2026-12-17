// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";

export function s4b_minute_compass_setup(e: el) {
  te = e;

  last = -2;
}
export function s4b_minute_compass_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_minute_compass_tick() {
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

 let p=c/900%4;
 aux=p==0?"HUONG BAC":p==1?"HUONG DONG":p==2?"HUONG NAM":"HUONG TAY";

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
