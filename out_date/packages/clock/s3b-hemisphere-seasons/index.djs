// Values use the board-local native clock. A negative reading is explicitly unavailable.
import { clock, date } from "sys/clock";
let te: el = none;
let de: el = none;
let last = -2;
let prevDay = -1;
let valid: str(24) = "";
let aux: str(24) = "";
let sep: str(1) = ":";
let cfg_south = 0;

export function s3b_hemisphere_seasons_setup(e: el, south: int) {
  te = e;
  cfg_south = clamp(south, 0, 1);
  last = -2;
}
export function s3b_hemisphere_seasons_bind(e: el) {
  de = e;
  last = -2;
}

export function s3b_hemisphere_seasons_tick() {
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

  if (d <= 0) { aux = "--"; }
  else {
    let m = d / 100 % 100;
    let season = (m % 12) / 3;
    if (cfg_south == 1) { season = (season + 2) % 4; }
    if (season == 0) { aux = "MUA DONG"; }
    else if (season == 1) { aux = "MUA XUAN"; }
    else if (season == 2) { aux = "MUA HE"; }
    else { aux = "MUA THU"; }
  }

  if (te != none) { te.text = valid; }
  if (de != none) { de.text = aux; }
}
