// lumix/countdown 0.1.1: count down to a date and time, to a time of day (every day), or for a duration. Up to 4
// countdowns (slots). Time from sys/clock (clock() seconds since 00:00, date() yyyymmdd); dates become day numbers with
// integer civil-calendar arithmetic, so days left are exact across months and leap years. A duration (cd_in) runs on
// the dt of update() and needs no clock. The target can come from data (a pushed field, or sys/net get) as numbers:
// cd_set(s, num(ngay), num(gio)). Numbers only: the scene writes the text (pad, str) or draws digits (lumix/clock).
import { clock, date } from "sys/clock";

let kind: int[4];      // 0 free, 1 date + time, 2 time of day every day, 3 duration
let tday: int[4];      // target day number (kind 1)
let tsec: int[4];      // target second of the day (kinds 1, 2)
let rms: int[4];       // ms left (kind 3)
let left: int[4];      // seconds left, rounded up (-1: the card has no time)
let span: int[4];      // seconds left when set (progress)
let st: int[4];        // bit 0 done, bit 1 just done (this tick), bit 2 the shown second changed
let used = 0;
let lday = -1;         // date() of the cached day number
let ltd = 0;

function day_no(ymd: int): int {
  let y = ymd / 10000;
  let m = ymd / 100 % 100;
  let yy = m <= 2 ? y - 1 : y;
  let era = (yy >= 0 ? yy : yy - 399) / 400;
  let yoe = yy - era * 400;
  let doy = (153 * ((m + 9) % 12) + 2) / 5 + ymd % 100 - 1;
  return era * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719468;
}

function slot(): int {
  if (used >= 4) { return -1; }
  used++;
  return used - 1;
}

function ok(s: int): bool { return s >= 0 && s < used; }

/** (Re)sets slot s to date ymd (yyyymmdd) at hhmm (e.g. 1830; 0 = midnight). Use it when the target comes from data. */
export function cd_set(s: int, ymd: int, hhmm: int) {
  if (!ok(s)) { return; }
  kind[s] = 1;
  tday[s] = day_no(ymd);
  tsec[s] = clamp(hhmm / 100, 0, 23) * 3600 + clamp(hhmm % 100, 0, 59) * 60;
  st[s] = 4;
  span[s] = -1;
}

/** New countdown to date ymd at hhmm. Slot 0..3, -1 when the four are taken. */
export function cd_date(ymd: int, hhmm: int): int {
  let s = slot();
  cd_set(s, ymd, hhmm);
  return s;
}

/** New countdown to second sec of every day (18 * 3600 = 18:00): after it, it counts to the next day's. Slot. */
export function cd_daily(sec: int): int {
  let s = slot();
  if (s >= 0) { kind[s] = 2; tsec[s] = clamp(sec, 0, 86399); st[s] = 4; span[s] = -1; }
  return s;
}

/** New countdown of ms milliseconds from now (no clock needed). Slot. */
export function cd_in(ms: int): int {
  let s = slot();
  if (s >= 0) { kind[s] = 3; rms[s] = max(0, ms); st[s] = 4; span[s] = -1; }
  return s;
}

/** Restarts a duration slot with ms milliseconds. */
export function cd_restart(s: int, ms: int) {
  if (ok(s) && kind[s] == 3) { rms[s] = max(0, ms); st[s] = 4; span[s] = -1; }
}

/** Advances every slot. Call once per frame from update(dt) (~30 steps a slot, 2 native calls). */
export function cd_tick(dt: time) {
  let c = clock();
  let today = c >= 0 ? date() : 0;
  if (today != lday) { lday = today; ltd = today > 0 ? day_no(today) : 0; }
  let td = ltd;
  let s = 0;
  while (s < used) {
    let l = -1;
    if (kind[s] == 3) {
      rms[s] = max(0, rms[s] - clamp(int(dt), 0, 1000));
      l = (rms[s] + 999) / 1000;
    } else if (c >= 0 && (kind[s] == 2 || today > 0)) {
      l = tsec[s] - c;
      if (kind[s] == 1) { l += (tday[s] - td) * 86400; } else if (l < 0) { l += 86400; }
      l = max(0, l);
    }
    let f = st[s] & 1;
    let ns = (l == 0 && kind[s] != 2 ? 1 : 0);
    ns = ns | (ns == 1 && f == 0 ? 2 : 0) | (l != left[s] ? 4 : 0);
    if (span[s] < 0 && l >= 0) { span[s] = max(1, l); }
    left[s] = l;
    st[s] = ns;
    s++;
  }
}

/** Seconds left on slot s, rounded up (0 once reached; -1 while the card has no time or s is not a slot). */
export function cd_left(s: int): int { return ok(s) ? left[s] : -1; }
/** Milliseconds left of a duration slot (cd_in), else cd_left(s) * 1000, at most 2147483000 (24.8 days: int32). */
export function cd_left_ms(s: int): int { return !ok(s) ? -1 : kind[s] == 3 ? rms[s] : clamp(left[s], 0, 2147483) * 1000; }
/** Parts of the time left: whole days, hours 0..23, minutes 0..59, seconds 0..59 (0 without time). */
export function cd_days(s: int): int { return max(0, cd_left(s)) / 86400; }
export function cd_hours(s: int): int { return max(0, cd_left(s)) / 3600 % 24; }
export function cd_mins(s: int): int { return max(0, cd_left(s)) / 60 % 60; }
export function cd_secs(s: int): int { return max(0, cd_left(s)) % 60; }
/** Reached (never for an every-day slot). */
export function cd_done(s: int): bool { return ok(s) && (st[s] & 1) != 0; }
/** Reached at the last cd_tick() (true for one frame: start the confetti here). */
export function cd_just_done(s: int): bool { return ok(s) && (st[s] & 2) != 0; }
/** The seconds left changed at the last cd_tick() (rewrite the text only then). */
export function cd_changed(s: int): bool { return ok(s) && (st[s] & 4) != 0; }
/** Progress 0..1000 since the slot was set (or since the clock came), for a bar. */
export function cd_progress(s: int): int {
  if (!ok(s) || left[s] < 0) { return 0; }
  return 1000 - muldiv(left[s], 1000, max(1, span[s]));
}

/** Progress bar w x h at x, y: done part in on, the rest in off (call from draw()). */
export function cd_bar(x: int, y: int, w: int, h: int, s: int, on: color, off: color) {
  let k = muldiv(w, cd_progress(s), 1000);
  fill(x, y, k, h, on);
  fill(x + k, y, w - k, h, off);
}
