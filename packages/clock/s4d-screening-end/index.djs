// clock/s4d-screening-end · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let filmMins = 92;

export function s4d_screening_end_setup(mainText: el, auxText: el, inputValue: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  filmMins = clamp(inputValue,15,150);
  s4d_screening_end_tick();
}

export function s4d_screening_end_tick() {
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
  let n = max(0,filmMins*60 - max(0,c-28800));
  main.text = pad(n/60,2) + ":" + pad(n%60,2) + " LEFT";
  aux.text = c<28800 ? "STARTS 08:00" : (n==0 ? "END OF SHOW" : "PLAYING");
}
