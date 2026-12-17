// clock/s4d-weekend-gate · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s4d_weekend_gate_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s4d_weekend_gate_tick();
}

export function s4d_weekend_gate_tick() {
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
  let w=weekday();
  aux.text=w<0 || w>6 ? "NO WEEKDAY" : (w>=5 ? "WEEKEND" : ("SAT IN "+str(5-w)+" DAYS"));
}
