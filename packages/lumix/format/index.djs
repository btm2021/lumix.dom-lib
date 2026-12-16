// lumix/format 0.1.0: the arithmetic of sign text. A function cannot return a string or take one (script.py:
// "hàm chỉ trả về void, int, fix, bool, color, time hoặc enum"), so this package returns the integer parts and the
// scene joins them with the core str / pad / vnd / fixed and "+" (README has the recipes). Lunar dates wait for
// sys/clock. Integer only, card-safe (.dpv).

/** Suffix of a short number: plain (under 1000, no suffix), k (thousand), m (million), b (billion). */
export enum Unit { plain, k, m, b }

// divisor of n's unit
function unit_div(n: int): int {
  let a = abs(n);
  if (a >= 1000000000) { return 1000000000; }
  if (a >= 1000000) { return 1000000; }
  if (a >= 1000) { return 1000; }
  return 1;
}

/** Unit of the short form of n: 1250 -> k, 7700000 -> m. */
export function fmt_short_unit(n: int): Unit {
  let d = unit_div(n);
  if (d == 1000) { return Unit.k; }
  if (d == 1000000) { return Unit.m; }
  if (d == 1000000000) { return Unit.b; }
  return Unit.plain;
}

/** Whole part of the short form (sign kept, truncated): 1250 -> 1, 7700000 -> 7, -1500 -> -1, 999 -> 999. */
export function fmt_short_whole(n: int): int {
  return n / unit_div(n);
}

/** First decimal of the short form, 0..9, or -1 when it should not be shown (no unit, 0, or 3-digit whole part):
 *  1250 -> 2 ("1,2K"), 7700000 -> 7 ("7,7M"), 2000 -> -1 ("2K"), 125000 -> -1 ("125K"). */
export function fmt_short_frac(n: int): int {
  let d = unit_div(n);
  if (d == 1) { return -1; }
  let a = abs(n);
  if (a / d >= 100) { return -1; }
  let f = (a % d) / (d / 10);
  return f == 0 ? -1 : f;
}

/** Whole days in a countdown of ms (negative counts as 0). */
export function fmt_cd_days(ms: int): int { return max(0, ms) / 86400000; }
/** Hours left after whole days, 0..23. */
export function fmt_cd_hours(ms: int): int { return max(0, ms) / 3600000 % 24; }
/** All hours (days included): for "49:05:10". */
export function fmt_cd_total_hours(ms: int): int { return max(0, ms) / 3600000; }
/** Minutes 0..59. */
export function fmt_cd_mins(ms: int): int { return max(0, ms) / 60000 % 60; }
/** Seconds 0..59. */
export function fmt_cd_secs(ms: int): int { return max(0, ms) / 1000 % 60; }
/** Tenths of a second 0..9. */
export function fmt_cd_tenths(ms: int): int { return max(0, ms) / 100 % 10; }
/** Seconds of a countdown, rounded up (what a "3, 2, 1" display wants: 2001 ms -> 3). */
export function fmt_cd_ceil_secs(ms: int): int { return (max(0, ms) + 999) / 1000; }

/** Hour on a 12-hour clock: 0 -> 12, 13 -> 1. */
export function fmt_hour12(h: int): int {
  let x = ((h % 12) + 12) % 12;
  return x == 0 ? 12 : x;
}

/** True from 12:00 to 23:59 (PM / "chiều tối"). */
export function fmt_pm(h: int): bool {
  return ((h % 24) + 24) % 24 >= 12;
}

/** Days since 1970-01-01 of a civil date (proleptic Gregorian; month 1..12). */
export function fmt_days(y: int, m: int, d: int): int {
  let yy = m <= 2 ? y - 1 : y;
  let era = (yy >= 0 ? yy : yy - 399) / 400;
  let yoe = yy - era * 400;
  let mp = (m + 9) % 12;
  let doy = (153 * mp + 2) / 5 + d - 1;
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return era * 146097 + doe - 719468;
}

// civil date of a day number: part 0 year, 1 month, 2 day
function civil(z0: int, part: int): int {
  let z = z0 + 719468;
  let era = (z >= 0 ? z : z - 146096) / 146097;
  let doe = z - era * 146097;
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
  let mp = (5 * doy + 2) / 153;
  let d = doy - (153 * mp + 2) / 5 + 1;
  let m = mp < 10 ? mp + 3 : mp - 9;
  if (part == 1) { return m; }
  if (part == 2) { return d; }
  return yoe + era * 400 + (m <= 2 ? 1 : 0);
}

/** Year of day number days. */
export function fmt_year(days: int): int { return civil(days, 0); }
/** Month 1..12 of day number days. */
export function fmt_month(days: int): int { return civil(days, 1); }
/** Day of month 1..31 of day number days. */
export function fmt_day(days: int): int { return civil(days, 2); }

/** Weekday of day number days: 0 Sunday (Chủ nhật), 1 Monday (Thứ 2) .. 6 Saturday (Thứ 7). */
export function fmt_weekday(days: int): int {
  return ((days % 7) + 11) % 7;
}

/** Days in month m (1..12) of year y. */
export function fmt_dim(y: int, m: int): int {
  if (m == 2) { return (y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)) ? 29 : 28; }
  if (m == 4 || m == 6 || m == 9 || m == 11) { return 30; }
  return 31;
}

/** n rounded to the nearest multiple of step (halves away from 0): fmt_round(7745000, 10000) = 7750000. */
export function fmt_round(n: int, step: int): int {
  if (step <= 1) { return n; }
  let h = step / 2;
  if (n >= 0) { return (n + h) / step * step; }
  return 0 - (h - n) / step * step;
}

/** part / whole in tenths of a percent, rounded half up: (1, 8) -> 125 (12,5 %). 0 when whole is 0. */
export function fmt_pct10(part: int, whole: int): int {
  if (whole == 0) { return 0; }
  let x = muldiv(part, 2000, whole);
  return (x + 1) / 2;
}

/** Number of digits of n (sign not counted): 0 -> 1, 7700000 -> 7. */
export function fmt_digits(n: int): int {
  let a = abs(n);
  let k = 1;
  while (a >= 10) { a = a / 10; k++; }
  return k;
}
