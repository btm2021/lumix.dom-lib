// clock/s4d-timed-entry · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let slotMin = 20;

export function s4d_timed_entry_setup(mainText: el, auxText: el, inputValue: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  slotMin = clamp(inputValue,5,45);
  s4d_timed_entry_tick();
}

export function s4d_timed_entry_tick() {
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
  let spacing = slotMin*60;
  let gap = min(spacing-c%spacing,86400-c);
  let target = (c+gap)%86400;
  aux.text = "NEXT " + pad(target/3600,2) + ":" + pad(target/60%60,2) + "  +" + pad(gap/60,2);
}
