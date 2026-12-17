// clock/s4d-gallery-hours · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

let main: el = none;
let aux: el = none;
let previous = -2;
let openAt = 8;

export function s4d_gallery_hours_setup(mainText: el, auxText: el, inputValue: int) {
  main = mainText;
  aux = auxText;
  previous = -2;
  openAt = clamp(inputValue,0,23);
  s4d_gallery_hours_tick();
}

export function s4d_gallery_hours_tick() {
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
  let rel = (c + 86400 - openAt * 3600) % 86400;
  let active = rel < 28800;
  let remain = (active ? 28800 : 86400) - rel;
  aux.text = (active ? "CLOSE " : "OPEN ") + pad(remain/3600,2) + ":" + pad(remain/60%60,2);
}
