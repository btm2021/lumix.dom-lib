// lumix/calendar 0.1.0: dates for signs. Today from sys/clock (date() yyyymmdd, weekday() 0 = Monday, lunar() mmdd of
// the lunar calendar, +10000 in a leap month), civil-date arithmetic in integers (days since 1970, days in a month,
// weekday of any date, add days), and canvas views: a month grid and a desk-calendar page (tờ lịch) with the lunar date.
// Card rules (.dpv): drawing only from draw(), colours written as constants at the call, text() after fill().
// Canvas text() has no Vietnamese marks on the test host (the 5x7 canvas font is ASCII): the page writes "THANG", "THU SAU";
// for marked text put a <text> element over the canvas and fill it from cal_*() (README).
import { date, weekday, lunar } from "sys/clock";
import { clk_dot2 } from "lumix/clock";

let ymd = -1;          // today yyyymmdd (0: the card has no time)
let wd = 0;            // 0 Monday .. 6 Sunday
let lun = 0;           // lunar mmdd (+10000 leap month), 0: unknown
let chg = false;
let vy = 0;            // month shown by cal_month(): 0 = the current one
let vm = 0;

/** Reads today from the card. Call from update() (3 native calls when the day changes, 1 otherwise). */
export function cal_tick() {
  let d = date();
  let ch = d != ymd;
  if (ch != chg) { chg = ch; }
  if (ch) {
    ymd = d;
    wd = d > 0 ? clamp(weekday(), 0, 6) : 0;
    lun = d > 0 ? max(0, lunar()) : 0;
  }
}

/** The card has the date. */
export function cal_ok(): bool { return ymd > 0; }
/** The day changed at the last cal_tick(). */
export function cal_changed(): bool { return chg; }
/** Today yyyymmdd (0 without time), year, month 1..12, day 1..31, weekday 0 Monday .. 6 Sunday. */
export function cal_ymd(): int { return max(0, ymd); }
export function cal_y(): int { return max(0, ymd) / 10000; }
export function cal_m(): int { return max(0, ymd) / 100 % 100; }
export function cal_d(): int { return max(0, ymd) % 100; }
export function cal_wd(): int { return wd; }
/** Lunar month 1..12 and day 1..30 of today (0 when the card has no lunar date); leap month flag. */
export function cal_lm(): int { return lun % 10000 / 100; }
export function cal_ld(): int { return lun % 100; }
export function cal_leap(): bool { return lun >= 10000; }

/** Days since 1970-01-01 of a civil date (proleptic Gregorian, month 1..12). */
export function cal_days(y: int, m: int, d: int): int {
  let yy = m <= 2 ? y - 1 : y;
  let era = (yy >= 0 ? yy : yy - 399) / 400;
  let yoe = yy - era * 400;
  let doy = (153 * ((m + 9) % 12) + 2) / 5 + d - 1;
  return era * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719468;
}

/** yyyymmdd of day number z (inverse of cal_days). */
export function cal_civil(z0: int): int {
  let z = z0 + 719468;
  let era = (z >= 0 ? z : z - 146096) / 146097;
  let doe = z - era * 146097;
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
  let mp = (5 * doy + 2) / 153;
  let d = doy - (153 * mp + 2) / 5 + 1;
  let m = mp < 10 ? mp + 3 : mp - 9;
  return (yoe + era * 400 + (m <= 2 ? 1 : 0)) * 10000 + m * 100 + d;
}

/** yyyymmdd n days after (n < 0: before) yyyymmdd ymd0. */
export function cal_add(ymd0: int, n: int): int {
  return cal_civil(cal_days(ymd0 / 10000, ymd0 / 100 % 100, ymd0 % 100) + n);
}

/** Weekday of a date, 0 Monday .. 6 Sunday (as weekday()). */
export function cal_wd_of(y: int, m: int, d: int): int {
  return ((cal_days(y, m, d) % 7) + 10) % 7;
}

/** Days in month m (1..12) of year y. */
export function cal_dim(y: int, m: int): int {
  if (m == 2) { return (y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)) ? 29 : 28; }
  if (m == 4 || m == 6 || m == 9 || m == 11) { return 30; }
  return 31;
}

/** Month shown by cal_month(): y, m (1..12); cal_view(0, 0) follows today. */
export function cal_view(y: int, m: int) {
  vy = y;
  vm = clamp(m, 0, 12);
}

/** Moves the shown month by n months (from today's when following today). */
export function cal_view_shift(n: int) {
  let k = (vm == 0 ? cal_y() * 12 + cal_m() - 1 : vy * 12 + vm - 1) + n;
  vy = k / 12;
  vm = k % 12 + 1;
}

/** Year and month shown by cal_month(). */
export function cal_view_y(): int { return vm == 0 ? cal_y() : vy; }
export function cal_view_m(): int { return vm == 0 ? cal_m() : vm; }

/**
 * Month grid: 7 columns (Monday first) x 6 rows of cw x ch px cells at x, y; day numbers in ink, Sundays in sun,
 * today in hi_ink on a hi_bg cell. 42 text() layers (fixed: the card sizes its layer pool at compile time).
 */
export function cal_month(x: int, y: int, cw: int, ch: int, ink: color, sun: color, hi_ink: color, hi_bg: color) {
  let my = cal_view_y();
  let mm = cal_view_m();
  let first = cal_wd_of(my, mm, 1);
  let n = cal_dim(my, mm);
  let td = my == cal_y() && mm == cal_m() ? cal_d() : 0;
  if (td > 0) {
    let i = first + td - 1;
    fill(x + i % 7 * cw, y + i / 7 * ch, cw - 1, ch, hi_bg);
  }
  let d = 1 - first;                               // day of the first cell
  let oy = y + (ch - 7) / 2;
  for (r in 0..6) {
    let xx = x + (cw - 11) / 2;
    for (c in 0..7) {
      text(d > 9 ? xx : xx + 3, oy, d >= 1 && d <= n ? str(d) : "", d == td ? hi_ink : c == 6 ? sun : ink);
      d++;
      xx += cw;
    }
    oy += ch;
  }
}

/** Weekday header of the grid: T2 .. T7, CN over 7 columns of cw px at x, y (7 text() layers). */
export function cal_month_head(x: int, y: int, cw: int, ink: color, sun: color) {
  for (c in 0..7) {
    text(x + c * cw + (cw - 11) / 2, y, c == 6 ? "CN" : "T" + str(c + 2), c == 6 ? sun : ink);
  }
}

/**
 * Desk-calendar page (tờ lịch) w x h at x, y: header band in accent with "THANG m" ("THANG m/yyyy" from 96 px wide),
 * the day in big dot-matrix digits (3x5 cells), the weekday ("THU SAU", "CHU NHAT") and the lunar date ("AL d/m",
 * " N" in a leap month) in ink on paper. Fits 64 x 64 and up. 3 text() layers.
 */
export function cal_sheet(x: int, y: int, w: int, h: int, paper: color, ink: color, accent: color) {
  fill(x, y, w, h, paper);
  fill(x, y, w, 9, accent);
  let s = max(2, min((h - 28) / 5, (w - 4) / 7));
  clk_dot2(x + (w - s * 7) / 2, y + 11 + (h - 28 - s * 5) / 2, cal_d(), s, 0, accent);
  text(x + 2, y + 1, w >= 96 ? "THANG " + str(cal_m()) + "/" + str(cal_y()) : "THANG " + str(cal_m()), paper);
  text(x + 2, y + h - 17, wd == 0 ? "THU HAI" : wd == 1 ? "THU BA" : wd == 2 ? "THU TU" : wd == 3 ? "THU NAM" :
    wd == 4 ? "THU SAU" : wd == 5 ? "THU BAY" : "CHU NHAT", ink);
  text(x + 2, y + h - 8, lun == 0 ? "AL --" : "AL " + str(cal_ld()) + "/" + str(cal_lm()) + (cal_leap() ? " N" : ""), ink);
}
