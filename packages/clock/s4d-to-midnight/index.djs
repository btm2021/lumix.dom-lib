// clock/s4d-to-midnight · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s4d_to_midnight_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s4d_to_midnight_tick();
}

export function s4d_to_midnight_tick() {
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
  let remain=86400-c;
  main.text=pad(remain/3600,2)+":"+pad(remain/60%60,2)+":"+pad(remain%60,2);
  aux.text="LOCAL "+pad(c/3600,2)+":"+pad(c/60%60,2);
}
