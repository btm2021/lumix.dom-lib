// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_delta = -300;

export function s3b_city_shift_setup(e: el, delta: int) {
  te = e;
  cfg_delta = clamp(delta, -1439, 1439);
  last = -2;
}
export function s3b_city_shift_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_city_shift_tick() {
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

  aux = "CARD " + valid;
  let t = (c + 86400 + cfg_delta * 60) % 86400;
  valid = pad(t / 3600, 2) + sep + pad(t / 60 % 60, 2) + sep + pad(t % 60, 2);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
