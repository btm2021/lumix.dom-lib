// lumix/pray 0.1.0: Islamic prayer times. Either computed on the card from latitude, longitude and time zone (sun
// position from the day number, fixed-point Q16.16 on the core sin / cos tables, inverse functions by bisection;
// methods MWL, ISNA, Egypt, Makkah, Karachi, JAKIM / Kemenag / MUIS) or set from a timetable (data, param). Then: the
// next prayer, seconds to it, the period now, a one-frame edge when a time begins (adhan), names in 4 languages.
// Times are minutes since 00:00 local; sunrise is shown but is not a prayer (pr_next skips it).
// Checked against the same formulas in floating point (PrayTimes.org method), not against an official timetable.
import { clock, date } from "sys/clock";

/** The six times of a day; functions take their int: pr_time(int(Pr.asr)) or pr_time(3). */
export enum Pr { fajr, sunrise, dhuhr, asr, maghrib, isha }
/** Calculation methods (Fajr / Isha sun angles): mwl 18 / 17, isna 15 / 15, egypt 19.5 / 17.5, makkah 18.5 / Isha
 *  90 min after Maghrib, karachi 18 / 18, jakim 20 / 18 (Malaysia, Indonesia, Singapore). */
export enum Method { mwl, isna, egypt, makkah, karachi, jakim }
/** Languages of pr_name(): English, Malay / Indonesian, Vietnamese (without marks: canvas font), Turkish (no marks). */
export enum Lang { en, ms, vi, tr }

let tm: int[6];        // minutes since 00:00, -1 unknown
let adj: int[6];       // minutes added to each (ihtiyat)
let lat = 0.0;         // degrees
let lon = 0.0;
let tzm = 0;           // minutes east of UTC
let meth = 0;
let asrk = 1;          // shadow factor: 1 Shafi'i, Maliki, Hanbali; 2 Hanafi
let auto = false;      // computed (true) or set (false)
let cday = -1;         // date() the times belong to
let step = 7;          // next item of the computation: 0 sun, 1..6 the times, 7 idle
let decl = 0.0;        // sun declination, degrees
let noon = 0.0;        // solar noon, minutes since 00:00 local
let sec = -1;          // clock()
let nx = -1;           // next prayer
let cur = -1;          // the period now (-1 before Fajr)
let left = -1;         // seconds to nx
let edge = false;

function day_no(ymd: int): int {
  let y = ymd / 10000;
  let m = ymd / 100 % 100;
  let yy = m <= 2 ? y - 1 : y;
  let era = (yy >= 0 ? yy : yy - 399) / 400;
  let yoe = yy - era * 400;
  let mp = (m + 9) % 12;
  let doy = (153 * mp + 2) / 5 + ymd % 100 - 1;
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return era * 146097 + doe - 719468;
}

// milli-degrees into 0..359999, then into fix degrees
function fdeg(md: int): fix {
  let m = (md % 360000 + 360000) % 360000;
  return fix(m / 1000) + fix(m % 1000) / 1000;
}

// arcsine in degrees of v (-1..1) by bisection (17 halvings of 180 degrees: 0.0014 degree)
function asin_d(v: fix): fix {
  let lo = -90.0;
  let hi = 90.0;
  let n = 17;
  while (n > 0) {
    let mid = (lo + hi) / 2;
    let s = sin(mid);
    if (s < v) { lo = mid; } else { hi = mid; }
    n--;
  }
  return (lo + hi) / 2;
}

// arctangent in degrees of v by bisection on sin(t) - v cos(t) over -90..90
function atan_d(v: fix): fix {
  let lo = -90.0;
  let hi = 90.0;
  let n = 17;
  while (n > 0) {
    let mid = (lo + hi) / 2;
    let s = sin(mid) - v * cos(mid);
    if (s < 0.0) { lo = mid; } else { hi = mid; }
    n--;
  }
  return (lo + hi) / 2;
}

// sun declination and solar noon of day ymd at lon / tzm
function sun(ymd: int) {
  let dn = day_no(ymd) - 10957;
  let dm = dn * 1000 + 500 - int(lon * 1000.0 / 360);                     // milli-days since J2000 at local noon (UT)
  let gm = 357529 + muldiv(dm, 98560028, 100000000);
  let qm = 280459 + muldiv(dm, 98564736, 100000000);
  let g = fdeg(gm);
  let q = fdeg(qm);
  let l = q + sin(g) * 1.915 + sin(g * 2) * 0.02;                         // ecliptic longitude
  let sl = sin(l);
  let sd = sin(23.439) * sl;
  decl = asin_d(sd);
  // right ascension: the root of x sin(t) - y cos(t) within 5 degrees of l
  let x = cos(l);
  let y = cos(23.439) * sl;
  let lo = l - 5.0;
  let hi = l + 5.0;
  let n = 15;
  while (n > 0) {
    let mid = (lo + hi) / 2;
    let s = x * sin(mid) - y * cos(mid);
    if (s < 0.0) { lo = mid; } else { hi = mid; }
    n--;
  }
  let eq = (q - (lo + hi) / 2) * 4;                                        // equation of time, minutes
  noon = 720.0 + fix(tzm) - lon * 4 - eq;
}

// minutes from noon to when the sun is at altitude a degrees (-1 if it never is: high latitudes)
function span(a: fix): fix {
  let c = (sin(a) - sin(lat) * sin(decl)) / (cos(lat) * cos(decl));
  if (c > 1.0 || c < -1.0) { return -1.0; }
  let h = asin_d(c);
  return (90.0 - h) * 4;
}

function fajr_a(): fix {
  switch (meth) {
    case 1: return -15.0;
    case 2: return -19.5;
    case 3: return -18.5;
    case 5: return -20.0;
    default: return -18.0;
  }
}

function isha_a(): fix {
  switch (meth) {
    case 1: return -15.0;
    case 2: return -17.5;
    case 4: return -18.0;
    case 5: return -18.0;
    default: return -17.0;
  }
}

function put(i: int, t: fix) { tm[i] = t < 0.0 ? -1 : (int(t + 0.5) + adj[i] + 1440) % 1440; }

// Asr: the sun's altitude when a shadow is asrk times the object plus the noon shadow
function asr_a(): fix {
  let d = abs(lat - decl);
  let t = fix(asrk) + sin(d) / cos(d);
  return atan_d(1.0 / t);
}

// one item of the computation for day cday: 0 the sun, 1 Fajr, 2 sunrise + Maghrib, 3 Dhuhr, 4 Asr, 5 Isha
function calc_item(k: int) {
  if (k == 0) { sun(cday); }
  let a = k == 1 ? fajr_a() : k == 4 ? asr_a() : k == 5 ? isha_a() : -0.833;
  let s = k == 0 || k == 3 || (k == 5 && meth == 3) ? 0.0 : span(a);
  let t = k == 1 || k == 2 ? noon - s : noon + s;
  if (k == 1) { put(0, s < 0.0 ? s : t); }
  if (k == 2) { put(1, s < 0.0 ? s : t); put(4, s < 0.0 ? s : noon + s); }
  if (k == 3) { put(2, noon); }
  if (k == 4) { put(3, s < 0.0 ? s : t); }
  if (k == 5 && meth == 3) { tm[5] = tm[4] < 0 ? -1 : (tm[4] - adj[4] + 90 + adj[5]) % 1440; }
  if (k == 5 && meth != 3) { put(5, s < 0.0 ? s : t); }
}

/**
 * Computes the times on the card: lat_e4, lon_e4 in 1/10000 degree (Hà Nội 21.0285, 105.8542 -> 210285, 1058542),
 * tz in minutes east of UTC (Việt Nam 420), method (Method), asr_factor 1 (Shafi'i) or 2 (Hanafi).
 * Recomputed each new day by pr_tick(), one item per frame (~300-700 steps each on the host tree).
 */
export function pr_setup(lat_e4: int, lon_e4: int, tz: int, method: Method, asr_factor: int) {
  lat = fix(lat_e4 / 10000) + fix(lat_e4 % 10000) / 10000;
  lon = fix(lon_e4 / 10000) + fix(lon_e4 % 10000) / 10000;
  tzm = clamp(tz, -720, 840);
  meth = int(method);
  asrk = clamp(asr_factor, 1, 2);
  auto = true;
  cday = -1;
}

/** Computes every time of day ymd at once (init(), or a test: ~2500 steps). */
export function pr_calc_day(ymd: int) {
  cday = ymd;
  calc_item(0);
  calc_item(1);
  calc_item(2);
  calc_item(3);
  calc_item(4);
  calc_item(5);
  step = 7;
}

/** Sets time i (0..5, Pr order) to minutes since 00:00 (a timetable from data or a param; stops the computation). */
export function pr_set(i: int, minutes: int) {
  if (i < 0 || i > 5) { return; }
  auto = false;
  tm[i] = minutes < 0 ? -1 : minutes % 1440;
}

/** Minutes added to time i (both computed and set times; the usual ihtiyat is 1..3). */
export function pr_adjust(i: int, minutes: int) {
  if (i < 0 || i > 5) { return; }
  let k = i;
  if (tm[k] >= 0) { tm[k] = (tm[k] - adj[k] + minutes + 1440) % 1440; }
  adj[k] = minutes;
}

// the next of fajr, dhuhr, asr, maghrib, isha after second c, and the period now
function locate(c: int) {
  let m = c / 60;
  let n = -1;
  let p = -1;
  for (i in 0..6) {
    if (i != 1 && tm[i] >= 0) {
      if (tm[i] <= m) { p = i; } else if (n < 0) { n = i; }
    }
  }
  let l = -1;
  if (n >= 0) {
    l = tm[n] * 60 - c;
  } else if (tm[0] >= 0) {
    n = 0;
    l = (tm[0] + 1440) * 60 - c;                  // tomorrow's Fajr (today's time: within a minute)
  }
  edge = p != cur && p >= 0 && tm[p] * 60 == c - c % 60;
  cur = p;
  nx = n;
  left = l;
}

/** Reads the clock, computes a new day's times (one item per frame), finds the next prayer. Call from update(). */
export function pr_tick() {
  let c = clock();
  if (auto && c >= 0) {
    let d = date();
    if (d != cday && d > 0) { cday = d; step = 0; }
  }
  if (step < 7) { calc_item(step); step++; if (step == 6) { step = 7; } }
  if (c != sec) {
    sec = c;
    if (c >= 0 && step == 7) { locate(c); } else { edge = false; }
  } else if (edge) {
    edge = false;
  }
}

/** All six times are known (computed or set). */
export function pr_ready(): bool { return step == 7 && tm[0] >= 0 && tm[2] >= 0 && tm[4] >= 0; }
/** Minutes since 00:00 of time i (-1 unknown), and its hour / minute. */
export function pr_time(i: int): int { return i >= 0 && i < 6 ? tm[i] : -1; }
export function pr_h(i: int): int { return max(0, pr_time(i)) / 60; }
export function pr_m(i: int): int { return max(0, pr_time(i)) % 60; }
/** The next prayer (sunrise skipped; after Isha: Fajr), as an int of Pr; -1 unknown. */
export function pr_next(): int { return nx; }
/** Seconds to the next prayer (-1 unknown). */
export function pr_left(): int { return left; }
/** The prayer whose time it is now (-1 before Fajr). */
export function pr_current(): int { return cur; }
/** A prayer time began at the last pr_tick() (one frame: start the adhan screen). */
export function pr_just(): bool { return edge; }

/** Name of time i in language lang at x, y in colour c (one text() layer; call from draw()). */
export function pr_name(x: int, y: int, i: int, lang: Lang, c: color) {
  let l = int(lang);
  text(x, y, l == 1 ? (i == 0 ? "Subuh" : i == 1 ? "Syuruk" : i == 2 ? "Zohor" : i == 3 ? "Asar" : i == 4 ? "Maghrib" : "Isyak") :
    l == 2 ? (i == 0 ? "Rang dong" : i == 1 ? "Mat troi moc" : i == 2 ? "Chinh ngo" : i == 3 ? "Xe chieu" : i == 4 ? "Hoang hon" : "Toi") :
    l == 3 ? (i == 0 ? "Imsak" : i == 1 ? "Gunes" : i == 2 ? "Ogle" : i == 3 ? "Ikindi" : i == 4 ? "Aksam" : "Yatsi") :
    (i == 0 ? "Fajr" : i == 1 ? "Sunrise" : i == 2 ? "Dhuhr" : i == 3 ? "Asr" : i == 4 ? "Maghrib" : "Isha"), c);
}
