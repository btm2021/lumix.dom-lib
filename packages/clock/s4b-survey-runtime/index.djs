// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/util";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_surveymin = 463;

export function s4b_survey_runtime_setup(e: el, surveymin: int) {
  te = e;
  cfg_surveymin = clamp(surveymin, 0, 1439);
  last = -2;
}
export function s4b_survey_runtime_bind(e: el) {
  de = e;
  last = -2;
}

export function s4b_survey_runtime_tick() {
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

 let r=max(0,c-cfg_surveymin*60);
 aux="CARD "+valid;
 valid=pad(r/3600,2)+sep+pad(r/60%60,2)+sep+pad(r%60,2);

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
