// clock/countdown 1.0.0: counts down to a time of day (every day, or once) or to a date and time, written into a
// text element as "HH:MM:SS", "MM:SS" under an hour, or "<days>N HH:MM:SS" (N = ngày) for a date.
// Technique: card clock through sys/util; dates turned into a day number with the integer civil-calendar
// algorithm (no tables), so "days left" is exact across months and leap years; texts rewritten once a second.
// Up to 4 countdowns at once (slots). Call countdown_tick() from update().
import { clock, date } from "sys/util";

const MAXS = 4;

let es: el[4];
let tsec: int[4];        // target second of the day
let tday: int[4];        // target day number (0: a time of day only)
let daily: bool[4];
let left: int[4];        // seconds left (-1: card has no time)
let used = 0;
let last = -2;
let hms: str(8) = "";    // strings live at module level: a function has no string locals

// days since 1970-01-01 of a yyyymmdd date (proleptic Gregorian)
function dayno(ymd: int): int {
  let y = ymd / 10000;
  let m = ymd / 100 % 100;
  let d = ymd % 100;
  if (m <= 2) { y -= 1; }
  let era = y / 400;
  let yoe = y - era * 400;
  let mp = (m + 9) % 12;
  let doy = (153 * mp + 2) / 5 + d - 1;
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return era * 146097 + doe - 719468;
}

function add(e: el, target: int, day: int, repeat: bool): int {
  if (used >= MAXS) { return -1; }
  let s = used;
  used++;
  es[s] = e;
  tsec[s] = clamp(target, 0, 86399);
  tday[s] = day;
  daily[s] = repeat;
  left[s] = -1;
  last = -2;                     // the next countdown_tick() writes every text
  return s;
}

/**
 * Counts down in text element e to a time of day given as seconds since 00:00 (e.g. 18 * 3600 for 18:00).
 * repeat: true = every day (after the target it counts to the next day's), false = stops at 00:00.
 * Returns the slot (0..3), -1 when all four are taken. The text is written at the next countdown_tick().
 */
export function countdown_setup(e: el, target: int, repeat: bool): int {
  return add(e, target, 0, repeat);
}

/** Counts down in text element e to date ymd (yyyymmdd) at second `target` of that day; stops at 0. Slot. */
export function countdown_to_date(e: el, ymd: int, target: int): int {
  return add(e, target, dayno(ymd), false);
}

/** Seconds left on slot s (0 once reached; -1 while the card has no time). */
export function countdown_left(s: int): int {
  if (s < 0 || s >= used) { return -1; }
  return left[s];
}

/** True once slot s reached its target (never for an every-day countdown). */
export function countdown_done(s: int): bool {
  if (s < 0 || s >= used) { return false; }
  return left[s] == 0;
}

/** Recomputes every slot and rewrites the texts when the second changed (~60 steps per slot then). */
export function countdown_tick() {
  let c = clock();
  if (c == last) { return; }
  last = c;
  let today = date();
  let s = 0;
  while (s < used) {
    if (c < 0 || (tday[s] != 0 && today <= 0)) {
      left[s] = -1;
      es[s].text = "--:--:--";
    } else {
      let l = tsec[s] - c;
      if (tday[s] != 0) {
        l += (tday[s] - dayno(today)) * 86400;
      } else if (l < 0 && daily[s]) {
        l += 86400;
      }
      left[s] = max(0, l);
      let days = left[s] / 86400;
      let r = left[s] % 86400;
      hms = pad(r / 60 % 60, 2) + ":" + pad(r % 60, 2);         // built in two steps: the nesting limit
      if (r >= 3600) { hms = pad(r / 3600, 2) + ":" + hms; }     // (32 levels) counts every '+' of a string
      if (days > 0) {
        if (r < 3600) { hms = "00:" + hms; }
        es[s].text = str(days) + "N " + hms;
      } else {
        es[s].text = hms;
      }
    }
    s++;
  }
}
