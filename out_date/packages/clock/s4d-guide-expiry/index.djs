// clock/s4d-guide-expiry · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let guideMins = 45;

export function s4d_guide_expiry_setup(mainText: el, auxText: el, inputValue: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  guideMins = clamp(inputValue,5,180);
  s4d_guide_expiry_tick();
}

export function s4d_guide_expiry_tick() {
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
  let target=c+guideMins*60;
  let x=target%86400;
  main.text=pad(x/3600,2)+":"+pad(x/60%60,2)+":"+pad(x%60,2);
  aux.text=target>=86400 ? "RETURN TOMORROW" : ("RETURN +"+str(guideMins)+"M");
}
