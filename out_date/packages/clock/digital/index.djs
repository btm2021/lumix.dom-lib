// clock/digital 1.0.0: a digital clock HH:MM or HH:MM:SS with a blinking colon, and an optional date line
// ("T5 11/12/2026" or "11/12/2026"). Technique: reads the card clock through sys/util (clock(), date(),
// weekday()), rewrites the texts only when the shown second changes; "--:--" while the card has no time.
// Call clock_tick() from update().
import { clock, date, weekday } from "sys/util";

let te: el = none;
let de: el = none;
let secs = false;
let blink = true;
let wd = true;
let last = -2;           // last second shown (-1: no time)
let lastd = -1;
let sep: str(1) = ":";   // strings live at module level: a function has no string locals
let hm: str(8) = "";
let ds: str(16) = "";

/**
 * Shows the time in text element e. seconds: HH:MM:SS instead of HH:MM. blinkv: the colon(s) blink
 * (off on odd seconds). Writes at once.
 */
export function clock_setup(e: el, seconds: bool, blinkv: bool) {
  te = e;
  secs = seconds;
  blink = blinkv;
  last = -2;
  clock_tick();
}

/** Also shows the date in text element d: "T5 11/12/2026" (withWeekday) or "11/12/2026"; "CN" is Sunday. */
export function clock_date(d: el, withWeekday: bool) {
  de = d;
  wd = withWeekday;
  lastd = -1;
  last = -2;
  clock_tick();
}

/** Rewrites the texts when the second (or the day) changed. ~30 steps when it does, ~6 otherwise. */
export function clock_tick() {
  let c = clock();
  if (c == last) { return; }
  last = c;
  if (te != none) {
    if (c < 0) {
      te.text = secs ? "--:--:--" : "--:--";
    } else {
      sep = blink && c % 2 == 1 ? " " : ":";
      hm = pad(c / 3600, 2) + sep + pad(c / 60 % 60, 2);
      te.text = secs ? hm + sep + pad(c % 60, 2) : hm;
    }
  }
  if (de != none) {
    let d = date();
    if (d != lastd) {
      lastd = d;
      if (d <= 0) {
        de.text = "--/--/----";
      } else {
        let w = weekday();
        ds = pad(d % 100, 2) + "/" + pad(d / 100 % 100, 2) + "/" + str(d / 10000);
        de.text = wd ? (w == 6 ? "CN " : "T" + str(w + 2) + " ") + ds : ds;
      }
    }
  }
}
