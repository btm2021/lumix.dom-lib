// clock/s3d-relay-panel · Lumix geometric instruments, edition D.
import { clock } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s3d_relay_panel_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s3d_relay_panel_tick();
}

export function s3d_relay_panel_tick() {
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
  main.text = pad(c / 3600,2) + ":" + pad(c / 60 % 60,2) + ":" + pad(c % 60,2);
  aux.text = "RELAY Q" + str(1 + c / 900 % 4) + "  SEC " + pad(c % 60,2);
}
