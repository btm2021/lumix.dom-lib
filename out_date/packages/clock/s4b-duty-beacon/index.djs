// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_pulse = 18;
let cfg_lit = 4;

export function s4b_duty_beacon_setup(e: el, pulse: int, lit: int) {
  te = e;
  cfg_pulse = clamp(pulse, 1, 1800);
  cfg_lit = clamp(lit, 1, 1799);
  last = -2;
}
export function s4b_duty_beacon_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_duty_beacon_tick() {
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

 let r=c%cfg_pulse;
 aux=cfg_lit>=cfg_pulse?"CHU KY KHONG HOP LE":r<cfg_lit?"PHA SANG "+str(r+1):"PHA NGHI "+str(r-cfg_lit+1);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
