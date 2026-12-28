// clock/s3d-half-day-tape · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s3d_half_day_tape_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s3d_half_day_tape_tick();
}

export function s3d_half_day_tape_tick() {
  let raw = clock();
  if (raw == previous) { return; }
  previous = raw;
  if (main == none || aux == none) { return; }
  if (raw < 0) {
    main.text = "--:--:--";
    aux.text = "CHUA CO GIO";
    return;
  }
  let c = clamp(raw,0,86399);
  let h = c / 3600 % 12;
  if (h == 0) { h = 12; }
  main.text = pad(h,2) + ":" + pad(c / 60 % 60,2) + ":" + pad(c % 60,2);
  aux.text = c < 43200 ? "AM  FIRST HALF" : "PM  SECOND HALF";
}
