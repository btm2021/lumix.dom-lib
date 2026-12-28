// clock/s4d-next-tour · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let spacingMin = 75;

export function s4d_next_tour_setup(mainText: el, auxText: el, inputValue: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  spacingMin = clamp(inputValue,15,90);
  s4d_next_tour_tick();
}

export function s4d_next_tour_tick() {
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
  let anchor=900;
  let stride=spacingMin*60;
  let remain = anchor-c;
  if(c>=anchor){remain=stride-(c-anchor)%stride;}
  if(c+remain>=86400){remain=86400-c+anchor;}
  let target=(c+remain)%86400;
  main.text=pad(remain/60,2)+":"+pad(remain%60,2)+" LEFT";
  aux.text="TOUR "+pad(target/3600,2)+":"+pad(target/60%60,2);
}
