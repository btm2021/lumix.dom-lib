// lumix/time 1.0.0: card clock, Vietnamese calendar words, lunar date, countdowns, opening hours.
// State (one copy per script): the current-second tracker of t_ms and the date/time snapshot of the countdowns.
// Numbers are -1 and texts "--" while the card has no time.
import { clock, date, weekday, lunar } from "sys/clock";

export function t_ok(): bool { return clock() >= 0; }
export function t_hour(): int { let c = clock(); if (c < 0) { return -1; } return c / 3600; }
export function t_hour12(): int {
  let c = clock();
  if (c < 0) { return -1; }
  return (c / 3600 + 11) % 12 + 1;
}
export function t_min(): int { let c = clock(); if (c < 0) { return -1; } return c / 60 % 60; }
export function t_sec(): int { let c = clock(); if (c < 0) { return -1; } return c % 60; }
export function t_day(): int { let d = date(); if (d <= 0) { return -1; } return d % 100; }
export function t_month(): int { let d = date(); if (d <= 0) { return -1; } return d / 100 % 100; }
export function t_year(): int { let d = date(); if (d <= 0) { return -1; } return d / 10000; }

/** 0 = Monday .. 6 = Sunday; -1 without time. */
export function t_weekday(): int { let w = weekday(); if (w < 0) { return -1; } return w; }

// lunar(): mmdd, +10000 in a leap month, 0 unknown (no time, or outside the card's table 2024..2050)
export function t_lunar_ok(): bool { return lunar() > 0; }
export function t_lunar_day(): int { let l = lunar(); if (l <= 0) { return -1; } return l % 100; }
export function t_lunar_month(): int { let l = lunar(); if (l <= 0) { return -1; } return l / 100 % 100; }
export function t_lunar_leap(): bool { return lunar() >= 10000; }

// ---- milliseconds inside the second
let ms_last = -1;
let ms_acc = 0;
let ms_sync = false;

/** Call once per update() with int(dt): 0..999 since the clock's second last changed; 0 until the first change. */
export function t_ms(dt: int): int {
  let c = clock();
  if (c < 0) { ms_last = -1; ms_sync = false; return 0; }
  if (c != ms_last) {
    ms_sync = ms_last >= 0;
    ms_last = c;
    ms_acc = 0;
  } else {
    ms_acc = min(ms_acc + dt, 999);
  }
  return ms_sync ? ms_acc : 0;
}

// ---- pure date arithmetic (dates are yyyymmdd, times are seconds of the day)

/** Day number of a date: only differences mean something. */
export function t_day_no(ymd: int): int {
  let y = ymd / 10000;
  let m = ymd / 100 % 100;
  if (m < 3) { y -= 1; m += 12; }
  return 365 * y + y / 4 - y / 100 + y / 400 + (153 * (m - 3) + 2) / 5 + ymd % 100;
}

/** Whole days from (d0, s0) to (d1, s1); 0 once reached. */
export function t_diff_days(d0: int, s0: int, d1: int, s1: int): int {
  let n = t_day_no(d1) - t_day_no(d0);
  if (s1 < s0) { n -= 1; }
  return max(n, 0);
}

/** The seconds (0..86399) left over after t_diff_days; 0 once reached. */
export function t_diff_secs(d0: int, s0: int, d1: int, s1: int): int {
  let n = t_day_no(d1) - t_day_no(d0);
  let s = s1 - s0;
  if (s < 0) { s += 86400; n -= 1; }
  return n < 0 ? 0 : s;
}

/** True from the target moment on. */
export function t_reached(d0: int, s0: int, d1: int, s1: int): bool {
  let a = t_day_no(d0);
  let b = t_day_no(d1);
  return a > b || (a == b && s0 >= s1);
}

/** Is second-of-day s inside [from, to)? from > to runs over midnight; from == to is the whole day. */
export function t_within(s: int, from: int, to: int): bool {
  if (from < to) { return s >= from && s < to; }
  return s >= from || s < to;
}

// ---- countdowns and hours against the card clock
let now_d = 0;
let now_s = -1;

// date and time of the same moment: read again if midnight passed in between
function snap(): bool {
  now_d = date();
  now_s = clock();
  if (date() != now_d) {
    now_d = date();
    now_s = clock();
  }
  return now_d > 0 && now_s >= 0;
}

/** Days left to day/month/year hour:minute; -1 without time. */
export function t_left_days(y: int, mo: int, d: int, h: int, mi: int): int {
  if (!snap()) { return -1; }
  return t_diff_days(now_d, now_s, y * 10000 + mo * 100 + d, h * 3600 + mi * 60);
}

/** Seconds (0..86399) left besides t_left_days; split with t_hh / t_mm / t_ss. -1 without time. */
export function t_left_secs(y: int, mo: int, d: int, h: int, mi: int): int {
  if (!snap()) { return -1; }
  return t_diff_secs(now_d, now_s, y * 10000 + mo * 100 + d, h * 3600 + mi * 60);
}

/** The target moment has come; false without time. */
export function t_done(y: int, mo: int, d: int, h: int, mi: int): bool {
  if (!snap()) { return false; }
  return t_reached(now_d, now_s, y * 10000 + mo * 100 + d, h * 3600 + mi * 60);
}

/** Seconds until the next hour:minute, every day (0 during that second); -1 without time. */
export function t_until(h: int, mi: int): int {
  let c = clock();
  if (c < 0) { return -1; }
  return (h * 3600 + mi * 60 - c + 86400) % 86400;
}

export function t_hh(s: int): int { if (s < 0) { return -1; } return s / 3600; }
export function t_mm(s: int): int { if (s < 0) { return -1; } return s / 60 % 60; }
export function t_ss(s: int): int { if (s < 0) { return -1; } return s % 60; }

/** Open now between h1:m1 and h2:m2 (may run over midnight); false without time (see t_ok). */
export function t_open(h1: int, m1: int, h2: int, m2: int): bool {
  let c = clock();
  if (c < 0) { return false; }
  return t_within(c, h1 * 3600 + m1 * 60, h2 * 3600 + m2 * 60);
}
