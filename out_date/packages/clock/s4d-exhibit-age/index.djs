// clock/s4d-exhibit-age · Lumix gallery and cinema collection, edition D.
import { clock, date, weekday } from "sys/util";

    let main: el = none;
    let aux: el = none;
    let previous = -2;

function leap(y: int): bool {
  return y % 400 == 0 || (y % 4 == 0 && y % 100 != 0);
}
function dayord(rawDate: int): int {
  let year = clamp(rawDate / 10000,2000,2099);
  let actualYear = rawDate / 10000;
  let mm = rawDate / 100 % 100;
  let dd = rawDate % 100;
  if (actualYear != year || mm < 1 || mm > 12 || dd < 1 || dd > 31) { return 0; }
  let total = 0;
  let cursor = 1;
  while (cursor <= mm && cursor <= 12) {
    let days = 31;
    if (cursor == 2) { days = leap(year) ? 29 : 28; }
    else if (cursor == 4 || cursor == 6 || cursor == 9 || cursor == 11) { days = 30; }
    if (cursor == mm) {
      if (dd > days) { return 0; }
      return total + dd;
    }
    total += days;
    cursor++;
  }
  return 0;
}
function serial(rawDate: int): int {
  let n = dayord(rawDate);
  if (n <= 0) { return -1; }
  let yy = clamp(rawDate / 10000 - 2000,0,99);
  return 365 * yy + (yy + 3) / 4 + n;
}

let openDate = 20261201;

    export function s4d_exhibit_age_setup(mainText: el, auxText: el, inputValue: int) {
      main = mainText;
      aux = auxText;
      previous = -2;
      openDate = clamp(inputValue,20000101,20991231);
      s4d_exhibit_age_tick();
    }

    export function s4d_exhibit_age_tick() {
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
  let dayIn=serial(date());
  let fromDay=serial(openDate);
  if(dayIn<0 || fromDay<0){aux.text="NO VALID DATE";}
  else if(dayIn<fromDay){aux.text="NOT YET OPEN";}
  else {aux.text="EXHIBIT DAY +"+pad(dayIn-fromDay,3);}
}
