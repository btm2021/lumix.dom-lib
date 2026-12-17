// clock/s3d-meridian-offset · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let shiftMin = 90;

export function s3d_meridian_offset_setup(mainText: el, auxText: el, shiftIn: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  shiftMin = clamp(shiftIn,-720,840);
  s3d_meridian_offset_tick();
}

export function s3d_meridian_offset_tick() {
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
  let v = (c + shiftMin * 60 + 86400) % 86400;
  main.text = pad(v / 3600,2) + ":" + pad(v / 60 % 60,2) + ":" + pad(v % 60,2);
  aux.text = "BOARD " + pad(c / 3600,2) + ":" + pad(c / 60 % 60,2);
}
