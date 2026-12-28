// clock/s3d-punchcard-bits · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let topBits: str(3) = ""; let bottomBits: str(3) = "";

export function s3d_punchcard_bits_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s3d_punchcard_bits_tick();
}

export function s3d_punchcard_bits_tick() {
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
  main.text = pad(c / 3600,2) + ":" + pad(c / 60 % 60,2) + ":" + pad(s,2);
  topBits = str(s / 32 % 2) + str(s / 16 % 2) + str(s / 8 % 2);
  bottomBits = str(s / 4 % 2) + str(s / 2 % 2) + str(s % 2);
  aux.text = "SEC " + topBits + " " + bottomBits;
}
