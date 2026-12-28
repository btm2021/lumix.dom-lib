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
let cfg_slotmin = 15;

export function s4b_sampling_gate_setup(e: el, slotmin: int) {
  te = e;
  cfg_slotmin = clamp(slotmin, 1, 120);
  last = -2;
}
export function s4b_sampling_gate_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_sampling_gate_tick() {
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

 let e=epoch();aux="CARD "+valid;
 if (e<0) {valid="--:--:--";}
 else {
   let period=cfg_slotmin*60;
   let r=period-e%period;
   valid=pad(r/3600,2)+sep+pad(r/60%60,2)+sep+pad(r%60,2);
 }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
