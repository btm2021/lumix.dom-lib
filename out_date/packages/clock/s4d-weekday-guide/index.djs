// clock/s4d-weekday-guide · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;


export function s4d_weekday_guide_setup(mainText: el, auxText: el) {
  main = mainText;
  aux = auxText;
  previous = -2;
  s4d_weekday_guide_tick();
}

export function s4d_weekday_guide_tick() {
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
  aux.text=w==0 ? "MONDAY" : (w==1 ? "TUESDAY" : (w==2 ? "WEDNESDAY" : (w==3 ? "THURSDAY" : (w==4 ? "FRIDAY" : (w==5 ? "SATURDAY" : (w==6 ? "SUNDAY" : "NO WEEKDAY"))))));
}
