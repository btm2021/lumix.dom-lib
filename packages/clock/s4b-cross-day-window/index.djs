// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_opens = 20;
let cfg_closes = 9;

export function s4b_cross_day_window_setup(e: el, opens: int, closes: int) {
  te = e;
  cfg_opens = clamp(opens, 0, 23);
  cfg_closes = clamp(closes, 0, 23);
  last = -2;
}
export function s4b_cross_day_window_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_cross_day_window_tick() {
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

 let h=c/3600;
 let active=cfg_opens<cfg_closes?(h>=cfg_opens&&h<cfg_closes):(h>=cfg_opens||h<cfg_closes);
 aux=cfg_opens==cfg_closes?"CA KHONG HOP LE":active?"DANG TRONG CA":"NGOAI CA";

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
