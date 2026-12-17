// clock/s3d-octal-register · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s3d_octal_register_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s3d_octal_register_tick();
}

export function s3d_octal_register_tick() {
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
  let s = c % 60;
  let encoded = (s / 8) * 10 + s % 8;
  main.text = pad(c / 3600,2) + ":" + pad(c / 60 % 60,2) + "." + pad(encoded,2);
  aux.text = "BASE 8 SEC  D=" + pad(s,2);
}
