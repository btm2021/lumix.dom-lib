// lumix/device 0.1.0: the board under the scene, through sys/ (ADR-0156): readings (temperature, uptime, RSSI, fps,
// RAM, firmware, panel size, colour bits...), control (brightness cap, screen on/off, next/prev/hold, emit), a
// brightness schedule by time of day, and the card's clock (time, date, weekday, lunar date, "has the card a time").
// Numbers only: a .dpv function cannot take or return a string, so text values (card name, fw string, IP) stay with
// the scene: import { text } from "sys/board" and call text(my_data, name) there (README).
import { clock, date, weekday, lunar, synced, epoch, tz } from "sys/clock";
import { get } from "sys/board";
import { emit, brightness, screen, next, prev, hold } from "sys/control";

/** board.get "no number" (ADR-0156 section 2): a negative temperature is a real value, so -1 is not used. */
export const DEV_NA = -2147483647 - 1;

// ------------------------------------------------------------------ readings (sys/board get, 1 step each)

/** true when a reading is a real number (not DEV_NA). */
export function dev_ok(v: int): bool { return v != DEV_NA; }
/** Board temperature, degrees C. */
export function dev_temp(): int { return get(temp_c); }
/** Seconds since boot. */
export function dev_uptime(): int { return get(uptime_s); }
/** Wi-Fi RSSI in dBm; DEV_NA when the card is not on a station link. */
export function dev_rssi(): int { return get(rssi); }
/** Frames the dp drew in the last second. */
export function dev_fps(): int { return get(fps); }
/** Free internal SRAM, bytes. */
export function dev_ram(): int { return get(free_ram); }
/** Free PSRAM, bytes. */
export function dev_psram(): int { return get(free_psram); }
/** Brightness in force, %. */
export function dev_level(): int { return get(brightness); }
/** Firmware as major * 10000 + minor * 100 + patch (1.7.4 = 10704). */
export function dev_fw(): int { return get(fw); }
/** Panel width and height in pixels, colour bits (4..6), refresh rate Hz. */
export function dev_panel_w(): int { return get(panel_w); }
export function dev_panel_h(): int { return get(panel_h); }
export function dev_bits(): int { return get(color_bits); }
export function dev_hz(): int { return get(refresh_hz); }
/** Running OTA slot (0/1), network (0 none, 1 AP only, 2 uplink), input voltage mV, ms this scene has run. */
export function dev_slot(): int { return get(slot); }
export function dev_net(): int { return get(net); }
export function dev_vin(): int { return get(vin_mv); }
export function dev_scene_ms(): int { return get(scene_ms); }

/** true when the firmware is at least major.minor.patch (false when unknown). */
export function dev_fw_at_least(major: int, minor: int, patch: int): bool {
  let v = get(fw);
  return v != DEV_NA && v >= major * 10000 + minor * 100 + patch;
}

/** RSSI as 0..4 bars (0 also when there is no station link). */
export function dev_rssi_bars(): int {
  let r = get(rssi);
  if (r == DEV_NA || r < -90) { return 0; }
  if (r >= -55) { return 4; }
  if (r >= -67) { return 3; }
  return r >= -78 ? 2 : 1;
}

// ------------------------------------------------------------------ control (sys/control)
// The card rate-limits these (bucket 4, 2 per second, per scene) and drops what is over. The lib keeps the same bucket
// (a little slower) and skips a call whose value did not change, so a scene that calls every frame costs nothing and
// never loses a request. Each returns true when it reached the card. The card undoes all of them when the scene stops.

let cap = -1;          // last brightness cap sent (-1: none)
let scr = -1;          // last screen state sent (-1 none, 0 off, 1 on)
let hld = -1;          // last hold sent
let ctok = 4;          // mirror of the card's control bucket
let ctt = 0;           // now() of the last refill

function ctl_take(): bool {
  let t = now();
  if (t < ctt) { ctt = t; }                      // now() restarts at 0 every 2^31 ms
  while (ctok < 4 && t - ctt >= 520) { ctok = ctok + 1; ctt = ctt + 520; }
  if (ctok >= 4) { ctt = t; }
  if (ctok <= 0) { return false; }
  ctok = ctok - 1;
  return true;
}

/** Caps the scene's brightness at pct (1..100; 100 = no cap). Only lowers below the user's / policy level. */
export function dev_light(pct: int): bool {
  let p = clamp(pct, 1, 100);
  if (p == cap || !ctl_take()) { return false; }
  cap = p;
  brightness(p);
  return true;
}

/** Screen off / on for this scene (the scene keeps running). */
export function dev_screen(on: bool): bool {
  let s = on ? 1 : 0;
  if (s == scr || !ctl_take()) { return false; }
  scr = s;
  screen(on);
  return true;
}

/** Holds the playlist on this item (auto release after 600 s or when the scene stops). */
export function dev_hold(on: bool): bool {
  let s = on ? 1 : 0;
  if (s == hld || !ctl_take()) { return false; }
  hld = s;
  hold(on);
  return true;
}

/** Card playlist: next / previous item (not go() inside the scene). No-op on a card without a playlist. */
export function dev_next(): bool {
  if (!ctl_take()) { return false; }
  next();
  return true;
}
export function dev_prev(): bool {
  if (!ctl_take()) { return false; }
  prev();
  return true;
}

/** Reports (name "dev<code>", v) to the outside (GET /api/v1/rt2 sys.emit). A scene with its own name calls
 * sys/control emit("name", v) itself: a lib function cannot take a string. Card limit: 8 per burst, 4 per second. */
export function dev_emit(code: int, v: int) { emit("dev" + str(code), v); }

// ------------------------------------------------------------------ brightness schedule by time of day

let sat: int[8];       // second of the day of each point, ascending
let spc: int[8];       // its level: 0 = screen off, 1..100 = brightness cap
let sn = 0;
let scur = -1;         // point in force (-1 none yet)
let slast = -2;        // second of the last check

/** Seconds of the day of h:m. */
export function dev_hm(h: int, m: int): int { return h * 3600 + m * 60; }

/** Removes every point. */
export function dev_sched_clear() { sn = 0; scur = -1; slast = -2; }

/** From second-of-day at (dev_hm(h, m)) on, the level is pct: 0 = screen off, 1..100 = brightness cap (100 = none).
 * Up to 8 points; the last point of the day also holds before the first one. false when full or at is out of range. */
export function dev_sched_at(at: int, pct: int): bool {
  if (sn >= 8 || at < 0 || at >= 86400) { return false; }
  let i = sn;
  while (i > 0 && sat[i - 1] > at) {
    sat[i] = sat[i - 1];
    spc[i] = spc[i - 1];
    i = i - 1;
  }
  sat[i] = at;
  spc[i] = clamp(pct, 0, 100);
  sn = sn + 1;
  scur = -1;
  slast = -2;
  return true;
}

/** Call from update(): applies the point in force once per second when it changed. Nothing while the card has no
 * time. Returns the level in force (0..100), -1 when none. About 5 steps, 20..40 on a second that changes the point. */
export function dev_sched_step(): int {
  let c = clock();
  if (c == slast || c < 0 || sn == 0) { return scur < 0 ? -1 : spc[scur]; }
  slast = c;
  let k = sn - 1;
  let i = 0;
  while (i < sn && sat[i] <= c) { k = i; i = i + 1; }
  if (k != scur) {
    let p = spc[k];
    let ok = p == 0 ? dev_screen(false) || scr == 0 : (dev_screen(true) || scr == 1) && (dev_light(p) || cap == p);
    if (ok) { scur = k; }
  }
  return scur < 0 ? -1 : spc[scur];
}

/** The level in force (0..100) or -1, without checking the clock. */
export function dev_sched_level(): int { return scur < 0 ? -1 : spc[scur]; }

// ------------------------------------------------------------------ time (sys/clock, the card's local time)

/** 0 no time yet, 1 from the RTC / not synced, 2 synced (SNTP / edge). */
export function dev_synced(): int { return synced(); }
/** true once the card has a time (synced or RTC). */
export function dev_has_time(): bool { return clock() >= 0; }
/** Seconds since local midnight, -1 without a time. */
export function dev_clock(): int { return clock(); }
export function dev_hour(): int { let c = clock(); return c < 0 ? -1 : c / 3600; }
export function dev_minute(): int { let c = clock(); return c < 0 ? -1 : c / 60 % 60; }
export function dev_second(): int { let c = clock(); return c < 0 ? -1 : c % 60; }
/** yyyymmdd, 0 without a time; and its parts (0 without a time). */
export function dev_date(): int { return date(); }
export function dev_year(): int { return date() / 10000; }
export function dev_month(): int { return date() / 100 % 100; }
export function dev_day(): int { return date() % 100; }
/** 0 = Monday .. 6 = Sunday; -1 without a time. Vietnamese label: sub("T2T3T4T5T6T7CN", 2 * w, 2) in the scene. */
export function dev_weekday(): int { return weekday(); }
/** Lunar date as mmdd (+10000 in a leap month), 0 without a time or outside 2024-2050; and its parts. */
export function dev_lunar(): int { return lunar(); }
export function dev_lunar_day(): int { return lunar() % 100; }
export function dev_lunar_month(): int { return lunar() / 100 % 100; }
export function dev_lunar_leap(): bool { return lunar() >= 10000; }
/** Unix seconds (UTC), 0 without a time; local offset in minutes. */
export function dev_epoch(): int { return epoch(); }
export function dev_tz(): int { return tz(); }

/** Seconds until second-of-day at (today, or tomorrow when it is past); -1 without a time. */
export function dev_until(at: int): int {
  let c = clock();
  if (c < 0) { return -1; }
  return c <= at ? at - c : at + 86400 - c;
}
