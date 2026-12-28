// clock/s3d-shift-epoch · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let startHour = 6;

export function s3d_shift_epoch_setup(mainText: el, auxText: el, hourIn: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  startHour = clamp(hourIn,0,23);
  s3d_shift_epoch_tick();
}

export function s3d_shift_epoch_tick() {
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
  let delta = (c - startHour * 3600 + 86400) % 86400;
  main.text = pad(delta / 3600,2) + ":" + pad(delta / 60 % 60,2) + ":" + pad(delta % 60,2);
  aux.text = "START " + pad(startHour,2) + ":00  LOCAL";
}
