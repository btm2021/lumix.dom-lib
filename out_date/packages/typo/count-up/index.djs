// typo/count-up 1.0.0: a number that counts from one value to another with an ease-out, written into a text
// element (plain digits or Vietnamese thousands dots via vnd()). Technique: cubic ease-out in Q16 integers,
// muldiv() for the 64-bit product, the text is rewritten only when the shown value changes.
// Up to 4 counters at once (slots). Call countup_step(dt) from update().

const MAXS = 4;

/** Number format: plain digits ("7700000") or with thousands dots ("7.700.000"). */
export enum Fmt { plain, vnd }

let es: el[4];
let a0: int[4];
let a1: int[4];
let dur: int[4];
let tt: int[4];
let cur: int[4];
let fm: int[4];           // Fmt as int: arrays of an enum type are not supported
let used = 0;

function show(s: int) {
  es[s].text = fm[s] == 1 ? vnd(cur[s]) : str(cur[s]);
}

/**
 * Counts in text element e from `from` to `to` in ms, ease-out, format f (Fmt.plain or Fmt.vnd).
 * Writes the start value at once. Returns the slot (0..3), -1 when all four are taken.
 * Prefix/suffix (currency, unit) go in a separate element: a function cannot take a string.
 */
export function countup_start(e: el, from: int, to: int, ms: time, f: Fmt): int {
  if (used >= MAXS) { return -1; }
  let s = used;
  used++;
  es[s] = e;
  a0[s] = from;
  a1[s] = to;
  dur[s] = max(1, int(ms));
  tt[s] = 0;
  cur[s] = from;
  fm[s] = f == Fmt.vnd ? 1 : 0;
  show(s);
  return s;
}

/** Starts slot s again, from its start value. */
export function countup_restart(s: int) {
  if (s < 0 || s >= used) { return; }
  tt[s] = 0;
  cur[s] = a0[s];
  show(s);
}

/** Value slot s shows now. */
export function countup_value(s: int): int {
  if (s < 0 || s >= used) { return 0; }
  return cur[s];
}

/** True when slot s has reached its end value. */
export function countup_done(s: int): bool {
  if (s < 0 || s >= used) { return true; }
  return tt[s] >= dur[s];
}

/** Advances every counter by dt (ms) and rewrites the texts whose value changed. Call from update(). */
export function countup_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let s = 0;
  while (s < used) {
    if (tt[s] < dur[s]) {
      tt[s] = min(dur[s], tt[s] + d);
      let u = 65536 - muldiv(tt[s], 65536, dur[s]);          // 1 - t, Q16
      let e = 65536 - muldiv(muldiv(u, u, 65536), u, 65536);  // 1 - (1 - t)^3 (u * u overflows int32)
      let v = a0[s] + muldiv(a1[s] - a0[s], e, 65536);
      if (tt[s] >= dur[s]) { v = a1[s]; }
      if (v != cur[s]) { cur[s] = v; show(s); }
    }
    s++;
  }
}
