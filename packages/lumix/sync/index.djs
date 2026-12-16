// lumix/sync 0.1.0: the same animation phase on every card at the same moment, from the real time (sys/clock): two faces
// of a sign, a row of cards, a wall. Phase = (ms since 1970-01-01 local + offset) mod period, computed without 64-bit
// numbers; the milliseconds inside a second come from the edge of clock() plus the dt of update(), so cards agree to a
// frame or two once their clocks agree (SNTP / edge sync of the card). Without the time it runs on the scene's own clock
// (sy_ok() false: not in sync). Use the phase to drive a tween, a slide index, a colour cycle.
import { clock, date } from "sys/clock";

let sec = -1;          // clock()
let ymd = -1;
let dno = 0;           // days since 1970-01-01 of ymd
let tt = 0;            // ms summed from dt
let t_edge = 0;        // tt at the last change of clock()
let locked = false;    // an edge was seen: ms inside the second are real
let off = 0;           // ms added (this card's lag)

function day_no(ymd0: int): int {
  let y = ymd0 / 10000;
  let m = ymd0 / 100 % 100;
  let yy = m <= 2 ? y - 1 : y;
  let era = (yy >= 0 ? yy : yy - 399) / 400;
  let yoe = yy - era * 400;
  let doy = (153 * ((m + 9) % 12) + 2) / 5 + ymd0 % 100 - 1;
  return era * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719468;
}

// a * b mod p for 0 <= a, b < p < 2^31: the int32 product wraps, the remainder fits
function mulmod(a: int, b: int, p: int): int {
  let q = muldiv(a, b, p);
  let r = a * b - q * p;
  return r < 0 ? r + p : r >= p ? r - p : r;
}

/** Phase in 0..period-1 of day number days (since 1970-01-01) at ms since 00:00: the same on every card. */
export function sy_phase_of(days: int, ms: int, period: int): int {
  let p = max(1, period);
  let dm = days % p;
  if (dm < 0) { dm += p; }
  let mm = ms % p;
  if (mm < 0) { mm += p; }
  let r = mulmod(dm, 86400000 % p, p) + mm;       // both < p: the sum may wrap
  return r < 0 || r >= p ? r - p : r;
}

/** Reads the clock. Call once per frame from update(dt). */
export function sy_tick(dt: time) {
  tt = (tt + clamp(int(dt), 0, 1000)) & 0x3FFFFFFF;
  let c = clock();
  if (c != sec) {
    if (sec >= 0 && c >= 0) { locked = true; }
    sec = c;
    t_edge = tt;
    let d = c >= 0 ? date() : 0;
    if (d != ymd) { ymd = d; dno = d > 0 ? day_no(d) : 0; }
  }
}

/** The card has the time (phases agree between cards). */
export function sy_ok(): bool { return sec >= 0 && ymd > 0; }
/** The ms inside the second are known (a change of clock() was seen): phases agree to a frame or two. */
export function sy_locked(): bool { return locked && sy_ok(); }
/** ms added to this card's time: a second face that should lag, or a wave along a row of cards (id * 200). */
export function sy_offset(ms: int) { off = ms; }
/** ms since 00:00 local (with the offset); the scene's own clock without the time. */
export function sy_ms(): int {
  if (!sy_ok()) { return (tt + off) & 0x3FFFFFFF; }
  let f = locked ? min(999, (tt - t_edge) & 0x3FFFFFFF) : 0;
  return sec * 1000 + f + off;
}

/** Phase 0..period-1 (ms) of now: the same on every card. */
export function sy_phase(period: int): int {
  if (!sy_ok()) { return sy_ms() % max(1, period); }
  let m = sy_ms();
  let d = dno;
  if (m < 0) { m += 86400000; d--; }
  if (m >= 86400000) { m -= 86400000; d++; }
  return sy_phase_of(d, m, period);
}

/** Which of n items (each shown period ms) is up now: slides in step across cards. */
export function sy_index(period: int, n: int): int {
  let p = max(1, period);
  return sy_phase(p * max(1, n)) / p;
}

/** Phase of now as 0..65535 (Q16) of period: a tween position. */
export function sy_t(period: int): int {
  let p = max(1, period);
  return muldiv(sy_phase(p), 65536, p);
}
