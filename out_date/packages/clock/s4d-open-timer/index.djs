// clock/s4d-open-timer · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s4d_open_timer_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s4d_open_timer_tick();
}

export function s4d_open_timer_tick() {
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
  let e=clamp(c-28800,0,32400);
  main.text=pad(e/3600,2)+":"+pad(e/60%60,2)+":"+pad(e%60,2);
  aux.text=c<28800 ? "BEFORE OPENING" : (c>=61200 ? "AFTER CLOSE" : "OPEN SINCE 08");
}
