// lumix/tween 0.1.0: numbers that go from a to b over time, with an ease (lumix/ease), a delay, a repeat count and
// yoyo. Pull model: the scene calls tw_step(dt) once per frame and reads tw_val(s) into whatever it drives
// (#box.x = tw_val(s);), because a package cannot hold element handles on the card (.dpv, docs/10 section 13).
// For one property with a linear or looping move, the core tween(e.prop, ...) costs no script steps at all: use it.
// tw_at() is the pure form (value at a given time); lumix/timeline uses the same rule.
import { ease_code, Ease } from "lumix/ease";

const NTW = 16;

let ta: int[16];       // from
let tb: int[16];       // to
let tdur: int[16];     // ms of one pass (>= 1)
let tdel: int[16];     // ms before the first pass
let tk: int[16];       // int(Ease)
let trep: int[16];     // extra passes: 0 once, n more, -1 forever
let tyo: int[16];      // 1: every other pass runs b -> a
let tt: int[16];       // ms since start (delay included)
let tv: int[16];       // value at tt
let tst: int[16];      // 0 free, 1 running, 2 paused
let nused = 0;         // slots ever handed out (the loop bound)

/** Value at ms after start: a until the delay is over, then (rep + 1) passes of dur ms (rep -1: forever),
 *  every other pass backwards when yoyo; after the last pass it stays at its end value. */
export function tw_at(a: int, b: int, dur: int, delay: int, k: int, rep: int, yoyo: bool, ms: int): int {
  let d = max(1, dur);
  let loc = ms - delay;
  if (loc <= 0) { return a; }
  let pass = loc / d;
  let p = 0;
  if (rep >= 0 && pass > rep) {
    pass = rep;
    p = 65536;
  } else {
    p = muldiv(loc % d, 65536, d);
  }
  if (yoyo && (pass & 1) == 1) { p = 65536 - p; }
  let e = ease_code(k, p);
  return a + muldiv(b - a, e, 65536);
}

/** Total ms of a tween (delay + all passes); -1 when it repeats forever. */
export function tw_total(dur: int, delay: int, rep: int): int {
  if (rep < 0) { return -1; }
  return delay + max(1, dur) * (rep + 1);
}

/** New running tween a -> b in ms along k. Returns its slot (0..15), -1 when all 16 are taken. */
export function tw_new(a: int, b: int, ms: time, k: Ease): int {
  let s = 0;
  while (s < nused && tst[s] != 0) { s++; }
  if (s >= NTW) { return -1; }
  if (s == nused) { nused++; }
  ta[s] = a;
  tb[s] = b;
  tdur[s] = max(1, int(ms));
  tdel[s] = 0;
  tk[s] = int(k);
  trep[s] = 0;
  tyo[s] = 0;
  tt[s] = 0;
  tv[s] = a;
  tst[s] = 1;
  return s;
}

function ok(s: int): bool {
  return s >= 0 && s < nused && tst[s] != 0;
}

function eval1(s: int) {
  let v = tw_at(ta[s], tb[s], tdur[s], tdel[s], tk[s], trep[s], tyo[s] == 1, tt[s]);
  tv[s] = v;
}

// Setters (delay, repeat, yoyo) take effect at the next tw_step; call them right after tw_new.

/** Wait ms before the first pass. Returns s, so calls nest: tw_delay(tw_new(...), 500ms). */
export function tw_delay(s: int, ms: time): int {
  if (ok(s)) { tdel[s] = max(0, int(ms)); }
  return s;
}

/** n more passes after the first (-1: forever). Returns s. */
export function tw_repeat(s: int, n: int): int {
  if (ok(s)) { trep[s] = max(-1, n); }
  return s;
}

/** Every other pass goes back b -> a. Returns s. */
export function tw_yoyo(s: int, on: bool): int {
  if (ok(s)) { tyo[s] = on ? 1 : 0; }
  return s;
}

/** Advance every running tween by dt. Call once per frame from update(). */
export function tw_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let s = 0;
  while (s < nused) {
    s++;
    if (tst[s - 1] != 1) { continue; }
    let i = s - 1;
    let end = tdel[i] + tdur[i] * (trep[i] + 1);
    if (trep[i] >= 0 && tt[i] >= end) { continue; }                   // finished: value already final
    let t1 = tt[i] + d;
    let per = tdur[i] * (tyo[i] + 1);
    let loc = t1 - tdel[i];
    if (trep[i] < 0 && loc >= per) { t1 = tdel[i] + loc % per; }      // forever: fold whole periods (runs for months)
    if (trep[i] >= 0) { t1 = min(t1, end); }                         // the clock stops at the end
    tt[i] = t1;
    let v = tw_at(ta[i], tb[i], tdur[i], tdel[i], tk[i], trep[i], tyo[i] == 1, t1);
    tv[i] = v;
  }
}

/** Current value of slot s (0 for a bad slot). */
export function tw_val(s: int): int {
  if (!ok(s)) { return 0; }
  return tv[s];
}

/** True when s has played all its passes (never for repeat -1); true for a bad slot. */
export function tw_done(s: int): bool {
  if (!ok(s)) { return true; }
  if (trep[s] < 0) { return false; }
  return tt[s] >= tdel[s] + tdur[s] * (trep[s] + 1);
}

/** Pause (true) or resume (false). */
export function tw_pause(s: int, on: bool) {
  if (ok(s)) { tst[s] = on ? 2 : 1; }
}

/** Jump to ms after start (delay included). */
export function tw_seek(s: int, ms: time) {
  if (!ok(s)) { return; }
  tt[s] = max(0, int(ms));
  eval1(s);
}

/** From the start again (delay included). */
export function tw_restart(s: int) {
  tw_seek(s, 0ms);
}

/** Retarget: from the value it shows now to b in ms, once, no delay (a price that changes, a bar that grows). */
export function tw_to(s: int, b: int, ms: time) {
  if (!ok(s)) { return; }
  ta[s] = tv[s];
  tb[s] = b;
  tdur[s] = max(1, int(ms));
  tdel[s] = 0;
  trep[s] = 0;
  tt[s] = 0;
  tst[s] = 1;
}

/** Give the slot back (tw_new may hand it out again). */
export function tw_free(s: int) {
  if (ok(s)) { tst[s] = 0; }
}
