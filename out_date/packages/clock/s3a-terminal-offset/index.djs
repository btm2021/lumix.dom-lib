// clock/s3a-terminal-offset, A second-zone HH:MM:SS readout using a fixed minute offset from the card local clock.
import { clock } from "sys/util";

let MAINV: el = none;
let AUXV: el = none;
let LAST = -2;
let OFFSET = 60;

export function s3a_terminal_offset_setup(mainv0: el, auxv0: el, offsetv: int) {
  MAINV = mainv0;
  AUXV = auxv0;
  OFFSET = clamp(offsetv, -720, 840);
  LAST = -2;
  s3a_terminal_offset_tick();
}
export function s3a_terminal_offset_tick() {
  let c = clock();
  if (c == LAST || MAINV == none || AUXV == none) { return; }
  LAST = c;
  if (c < 0 || c >= 86400) {
    MAINV.text = "--:--";
    AUXV.text = "--:--";
    return;
  }
  let z = (c + OFFSET * 60 + 86400) % 86400;
  MAINV.text = pad(z / 3600, 2) + ":" + pad(z / 60 % 60, 2) + ":" + pad(z % 60, 2);
  AUXV.text = (OFFSET >= 0 ? "+" + str(OFFSET) : str(OFFSET)) + " PHUT";
}
