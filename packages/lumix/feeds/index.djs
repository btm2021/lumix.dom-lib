// lumix/feeds 0.1.0: standard fields of live data for signs (gold, exchange rates, weather, lottery) and how to show
// them: value, previous value, trend (up / down), age and staleness, a flash after a change, weather-code icons and trend
// arrows on a canvas. The data comes in through the scene (a module has no data / on): declare a data field, subscribe
// it (sys/data) or fetch it (sys/net), and pass the number: on("data:gia", () => fd_set(int(Feed.gold_buy), num(gia))).
// Channel names and units: README. Numbers only; the scene writes text with vnd() / str() / pad().

/** The standard fields. Units: gold in thousand VND per lượng (85500 = 85.500.000 đ), exchange rates in VND,
 *  temp in tenths of a degree C (285 = 28,5 °C), humid in %, wcode a WMO weather code (0..99), rain in tenths of a mm,
 *  lotto the special prize as a number; custom1..4 free. */
export enum Feed { gold_buy, gold_sell, usd_buy, usd_sell, eur_buy, eur_sell, temp, humid, wcode, rain, lotto, custom1,
  custom2, custom3, custom4 }
/** Sky of a WMO weather code (fd_sky). */
export enum Sky { clear, partly, cloudy, fog, drizzle, rain, snow, storm }

let v: int[15];        // value
let pv: int[15];       // previous value
let tr: int[15];       // trend of the last change: -1, 0, 1
let ag: int[15];       // ms since set, -1 never
let fl: int[15];       // ms of flash left

/** Sets field f (Feed as int) to x: from on("data:...") or a fetch. The first value has trend 0. */
export function fd_set(f: int, x: int) {
  if (f < 0 || f > 14) { return; }
  if (ag[f] >= 0) {
    if (x != v[f]) { tr[f] = x > v[f] ? 1 : -1; pv[f] = v[f]; fl[f] = 3000; }
  } else {
    pv[f] = x;
    tr[f] = 0;
  }
  v[f] = x;
  ag[f] = 0;
}

/** Marks every field as never set (call from init(): ages start at -1). */
export function fd_reset() {
  for (i in 0..15) { ag[i] = -1; tr[i] = 0; fl[i] = 0; }
}

/** Ages every field by dt. Call from update(dt) (~100 steps). */
export function fd_tick(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let i = 0;
  while (i < 15) {
    if (ag[i] >= 0 && ag[i] < 0x3FFFFFFF) { ag[i] += d; }
    if (fl[i] > 0) { fl[i] = max(0, fl[i] - d); }
    i++;
  }
}

function ok(f: int): bool { return f >= 0 && f < 15; }

/** Value of field f (0 before the first). */
export function fd_get(f: int): int { return ok(f) ? v[f] : 0; }
/** The value before the last change. */
export function fd_prev(f: int): int { return ok(f) ? pv[f] : 0; }
/** Direction of the last change: 1 up, -1 down, 0 none yet. */
export function fd_trend(f: int): int { return ok(f) ? tr[f] : 0; }
/** Size of the last change (value - previous). */
export function fd_delta(f: int): int { return ok(f) ? v[f] - pv[f] : 0; }
/** The field has a value. */
export function fd_has(f: int): bool { return ok(f) && ag[f] >= 0; }
/** ms since the last value (-1 never). */
export function fd_age(f: int): int { return ok(f) ? ag[f] : -1; }
/** No value, or older than max_ms: show "--" or grey it. */
export function fd_stale(f: int, max_ms: int): bool { return !ok(f) || ag[f] < 0 || ag[f] > max_ms; }
/** Within 3 s of a change: blink with (fd_flash(f) && (ms / 250) % 2 == 0) or colour it. */
export function fd_flash(f: int): bool { return ok(f) && fl[f] > 0; }
/** ms of the flash left (0..3000), for a fade. */
export function fd_flash_ms(f: int): int { return ok(f) ? fl[f] : 0; }

/** Change in tenths of a percent of the previous value (rounded toward 0): 85500 after 85000 -> 5 (0,5 %). */
export function fd_pct10(f: int): int {
  if (!ok(f) || pv[f] == 0) { return 0; }
  return muldiv(v[f] - pv[f], 1000, abs(pv[f]));
}

/** Sky of WMO weather code c: 0 clear, 1-2 partly, 3 cloudy, 45-48 fog, 51-57 drizzle, 61-67 / 80-82 rain,
 *  71-77 / 85-86 snow, 95-99 storm. */
export function fd_sky(c: int): Sky {
  if (c <= 0) { return Sky.clear; }
  if (c <= 2) { return Sky.partly; }
  if (c == 3) { return Sky.cloudy; }
  if (c >= 45 && c <= 48) { return Sky.fog; }
  if (c >= 51 && c <= 57) { return Sky.drizzle; }
  if ((c >= 61 && c <= 67) || (c >= 80 && c <= 82)) { return Sky.rain; }
  if ((c >= 71 && c <= 77) || c == 85 || c == 86) { return Sky.snow; }
  if (c >= 95) { return Sky.storm; }
  return Sky.cloudy;
}

/**
 * Weather icon 16 x 12 at x, y for sky s (int of Sky); ph = animation phase (e.g. ms / 100) moves the drops and
 * flakes. Colours: sun, cloud, drop (rain, snow, lightning). Fills only (~20-60 steps).
 */
export function fd_icon(x: int, y: int, s: int, ph: int, sun: color, cloud: color, drop: color) {
  if (s == 0 || s == 1) {                                         // sun: a disc of 3 rows and 4 rays
    let sx = s == 0 ? x + 4 : x + 1;
    fill(sx + 1, y + 2, 6, 6, sun);
    fill(sx, y + 3, 8, 4, sun);
    fill(sx + 3, y, 2, 1, sun);
    fill(sx + 3, y + 9, 2, 1, sun);
    fill(sx - 2, y + 4, 1, 2, sun);
    fill(sx + 9, y + 4, 1, 2, sun);
  }
  if (s == 0) { return; }
  let cy = s == 1 ? y + 5 : y + 2;                                // cloud: two humps over a flat base
  fill(x + 3, cy, 5, 2, cloud);
  fill(x + 8, cy - 1, 5, 3, cloud);
  fill(x + 1, cy + 2, 14, 3, cloud);
  if (s == 3) {                                                   // fog: three bars
    fill(x, y + 8, 16, 1, cloud);
    fill(x + 2, y + 10, 12, 1, cloud);
  }
  let k = ph % 3;
  if (s == 4 || s == 5) {                                         // drizzle: 2 drops, rain: 4 drops falling
    fill(x + 3, y + 8 + k, 1, 2, drop);
    fill(x + 9, y + 8 + (k + 1) % 3, 1, 2, drop);
    if (s == 5) {
      fill(x + 6, y + 8 + (k + 2) % 3, 1, 2, drop);
      fill(x + 12, y + 8 + k, 1, 2, drop);
    }
  }
  if (s == 6) {                                                   // snow: flakes
    fill(x + 3, y + 8 + k, 2, 2, drop);
    fill(x + 8, y + 9 + (k + 1) % 2, 2, 2, drop);
    fill(x + 12, y + 8 + (k + 2) % 3, 2, 2, drop);
  }
  if (s == 7 && k != 2) {                                         // storm: a lightning bolt, off one frame in three
    fill(x + 8, y + 7, 2, 2, drop);
    fill(x + 7, y + 9, 2, 1, drop);
    fill(x + 6, y + 10, 2, 2, drop);
  }
}

/** Trend arrow 5 x 5 at x, y: up in up colour, down in down colour, 0 (no change yet) a dash in flat. */
export function fd_arrow(x: int, y: int, trend: int, up: color, down: color, flat: color) {
  if (trend > 0) {
    fill(x + 2, y, 1, 1, up);
    fill(x + 1, y + 1, 3, 1, up);
    fill(x, y + 2, 5, 1, up);
    fill(x + 2, y + 3, 1, 2, up);
  } else if (trend < 0) {
    fill(x + 2, y, 1, 2, down);
    fill(x, y + 2, 5, 1, down);
    fill(x + 1, y + 3, 3, 1, down);
    fill(x + 2, y + 4, 1, 1, down);
  } else {
    fill(x, y + 2, 5, 1, flat);
  }
}
