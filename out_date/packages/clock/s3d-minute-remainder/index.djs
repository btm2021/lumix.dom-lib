// clock/s3d-minute-remainder · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s3d_minute_remainder_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s3d_minute_remainder_tick();
}

export function s3d_minute_remainder_tick() {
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
  let left = 60 - c % 60;
  main.text = pad(left,2) + " SEC";
  aux.text = "LOCAL " + pad(c / 3600,2) + ":" + pad(c / 60 % 60,2) + ":" + pad(c % 60,2);
}
