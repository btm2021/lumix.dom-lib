// lumix/data: real numbers for templates. int32 only; every script gets its own copy of this state.
// Series slots k and fetch slots k are both 0..3.
import { get, status } from "sys/net";
import { age } from "sys/data";

const LIMIT = 2147483647;
const HIST = 32;
const GAP_MS = 5000;   // card limit is 12 requests a minute per scene (ADR-0156 section 5)

// ---------------------------------------------------------------- fetch
let f_last: int[4];    // now() of the last attempt
let f_wait: int[4];    // ms to wait after it
let f_fails: int[4];
let f_code: int[4];    // last status(): HTTP code, < 0 card error, 0 nothing yet
let f_busy: int = 0;   // slot + 1 of the request in flight
let f_any: int = 0;    // now() of the last get() of any slot
let f_sent: int = 0;   // 1 once any get() was made

function f_done(k: int, code: int) {
  f_busy = 0;
  f_code[k] = code;
  if (code >= 200 && code < 300) {
    f_fails[k] = 0;
  } else {
    f_fails[k] = min(f_fails[k] + 1, 7);
    f_wait[k] = min(10000 << (f_fails[k] - 1), 600000);
  }
}

// Call every frame from update(). Starts GET url (a "#a.b[2].c" fragment picks the field into d) when slot k is due.
// Returns true on the one frame a 2xx answer arrived.
export function d_fetch(k: int, d: data, url: str, every_s: int): bool {
  let t: int = now();
  if (f_busy == k + 1) {
    let st: int = status();
    if (st == 0 && ((t - f_last[k]) & LIMIT) < 30000) { return false; }
    f_done(k, st == 0 ? -7 : st);
    return f_fails[k] == 0;
  }
  if (f_busy != 0 || ((t - f_last[k]) & LIMIT) < f_wait[k]) { return false; }
  if (f_sent == 1 && ((t - f_any) & LIMIT) < GAP_MS) { return false; }
  f_last[k] = t;
  f_any = t;
  f_sent = 1;
  f_wait[k] = clamp(every_s, 5, 86400) * 1000;
  let r: int = get(d, url);
  if (r == 0) {
    f_busy = k + 1;
  } else if (r == -3 || r == -4) {
    f_wait[k] = GAP_MS;          // rate / busy: not a failure, try again soon
  } else {
    f_done(k, r);
  }
  return false;
}

export function d_fails(k: int): int { return f_fails[k]; }
export function d_code(k: int): int { return f_code[k]; }

// ---------------------------------------------------------------- age
// Seconds since d last changed, -1 when never or not tracked (tracked: sys/data subscribe in the scene's init(),
// d_fetch, pick).
export function d_age_s(d: data): int {
  let a: int = int(age(d));
  return a < 0 ? -1 : a / 1000;
}
export function d_old(d: data, max_s: int): bool {
  let a: int = int(age(d));
  return a < 0 || a / 1000 > max_s;
}

// ---------------------------------------------------------------- text to integer
let p_val: int = 0;
let p_good: bool = false;

// "85.5" at scale 10 is 855. Accepts "85,5", "1.234.567", "1.234,5", "1,234.5", a sign, spaces, a trailing %.
// One separator followed by exactly 3 digits after 1..3 digits ("85.500") is a thousands separator.
// Returns 0 and d_ok() false for anything else or a result outside +-2147483647.
export function d_num(s: str, scale: int): int {
  p_val = 0;
  p_good = false;
  let n: int = len(s);
  let i: int = 0;
  let end: int = n;
  while (i < end && sub(s, i, 1) == " ") { i++; }
  while (end > i && sub(s, end - 1, 1) == " ") { end--; }
  if (end > i && sub(s, end - 1, 1) == "%") { end--; }
  while (end > i && sub(s, end - 1, 1) == " ") { end--; }
  let neg: bool = false;
  if (i < end && (sub(s, i, 1) == "-" || sub(s, i, 1) == "+")) {
    neg = sub(s, i, 1) == "-";
    i++;
  }
  // pass 1: check the shape and find the decimal separator
  let start: int = i;
  let group: int = 0;      // digits in the current group
  let first: int = 0;      // digits in the first group
  let dots: int = 0;
  let commas: int = 0;
  let last: int = -1;      // index of the last separator
  let last_dot: bool = false;
  let mid3: bool = true;   // every group closed after the first has 3 digits
  let digits: int = 0;
  for (; i < end; i++) {
    if (sub(s, i, 1) == "." || sub(s, i, 1) == ",") {
      if (dots + commas == 0) { first = group; }
      else if (group != 3) { mid3 = false; }
      last_dot = sub(s, i, 1) == ".";
      if (last_dot) { dots++; } else { commas++; }
      last = i;
      group = 0;
    } else {
      if (num(sub(s, i, 1)) == 0 && sub(s, i, 1) != "0") { return 0; }
      group++;
      digits++;
    }
  }
  if (digits == 0 || (last >= 0 && group == 0)) { return 0; }
  let seps: int = dots + commas;
  let grouped: bool = first >= 1 && first <= 3 && mid3;
  let dec: int = end;      // index of the decimal separator
  if (dots > 0 && commas > 0) {
    if ((last_dot ? dots : commas) != 1 || !grouped) { return 0; }
    dec = last;
  } else if (seps == 1) {
    if (!(group == 3 && grouped && sub(s, start, 1) != "0")) { dec = last; }
  } else if (seps > 1) {
    if (!grouped || group != 3) { return 0; }
  }
  // pass 2: the value
  let ip: int = 0;
  let fv: int = 0;         // up to 6 decimals
  let fd: int = 1;
  for (i = start; i < end; i++) {
    let c: int = num(sub(s, i, 1));
    if (c == 0 && sub(s, i, 1) != "0") { continue; }
    if (i < dec) {
      if (ip > 214748364 || (ip == 214748364 && c > 7)) { return 0; }
      ip = ip * 10 + c;
    } else if (fd < 1000000) {
      fv = fv * 10 + c;
      fd = fd * 10;
    }
  }
  let sc: int = clamp(scale, 1, 1000000);
  let fr: int = (muldiv(fv, sc * 2, fd) + 1) / 2;
  if (ip > (LIMIT - fr) / sc) { return 0; }
  p_val = ip * sc + fr;
  if (neg) { p_val = -p_val; }
  p_good = true;
  return p_val;
}
export function d_ok(): bool { return p_good; }

// ---------------------------------------------------------------- series: history, change, chart scale
let h: int[128];       // 4 rings of HIST
let h_n: int[4];
let h_head: int[4];    // next write position
let h_lo: int[4];
let h_hi: int[4];
let h_cur: int[4];
let h_ref: int[4];     // last value that differed from the current one
let h_sc: int[4];
let h_bad: int[4];
let h_old: int[4];

export function d_push(k: int, v: int) {
  if (v < -LIMIT) { v = -LIMIT; }
  if (h_n[k] == 0) { h_ref[k] = v; }
  else if (v != h_cur[k]) { h_ref[k] = h_cur[k]; }
  h_cur[k] = v;
  h_bad[k] = 0;
  h[k * HIST + h_head[k]] = v;
  h_head[k] = (h_head[k] + 1) % HIST;
  if (h_n[k] < HIST) { h_n[k] = h_n[k] + 1; }
  let lo: int = v;
  let hi: int = v;
  for (let i = 0; i < h_n[k]; i++) {
    lo = min(lo, h[k * HIST + i]);
    hi = max(hi, h[k * HIST + i]);
  }
  h_lo[k] = lo;
  h_hi[k] = hi;
}
// Parse s and push it. A bad value keeps the history but d_has(k) goes false until a good one.
export function d_feed(k: int, s: str, scale: int): bool {
  h_sc[k] = clamp(scale, 1, 1000000);
  let v: int = d_num(s, scale);
  if (!p_good) { h_bad[k] = 1; return false; }
  d_push(k, v);
  return true;
}
// The caller marks the series too old to show: d_set_old(0, d_old(vang, 900)) in update().
export function d_set_old(k: int, old: bool) { h_old[k] = old ? 1 : 0; }
export function d_has(k: int): bool { return h_n[k] > 0 && h_bad[k] == 0 && h_old[k] == 0; }
export function d_last(k: int): int { return h_cur[k]; }
export function d_prev(k: int): int { return h_ref[k]; }
export function d_scale(k: int): int { return h_sc[k] > 1 ? h_sc[k] : 1; }
export function d_count(k: int): int { return h_n[k]; }
// i = 0 is the oldest kept value.
export function d_at(k: int, i: int): int {
  if (i < 0 || i >= h_n[k]) { return 0; }
  return h[k * HIST + (h_head[k] - h_n[k] + i + HIST) % HIST];
}
// d_at scaled to 0..1000 between the lowest and highest kept value (flat series: 500), -1 outside.
export function d_bar(k: int, i: int): int {
  if (i < 0 || i >= h_n[k]) { return -1; }
  let v: int = h[k * HIST + (h_head[k] - h_n[k] + i + HIST) % HIST];
  let lo: int = h_lo[k];
  let span: int = h_hi[k] - lo;
  if (span == 0) { return 500; }
  if (span < 0) {      // wider than int32: halve both ends
    v = v >> 1;
    lo = lo >> 1;
    span = (h_hi[k] >> 1) - lo;
  }
  return muldiv(v - lo, 1000, span);
}
// +1 up, -1 down, 0 unchanged since the start.
export function d_trend(k: int): int {
  return h_cur[k] > h_ref[k] ? 1 : h_cur[k] < h_ref[k] ? -1 : 0;
}
// Change from d_prev in tenths of a percent (12 = +1,2%), clamped to +-99999; 0 when d_prev is 0.
export function d_change(k: int): int {
  let a: int = h_cur[k];
  let b: int = h_ref[k];
  if (b == 0 || a == b) { return 0; }
  let diff: int = a - b;
  let up: bool = a > b;
  if ((up && diff < 0) || (!up && diff > 0) || abs(diff) / 100 >= abs(b)) { return up ? 99999 : -99999; }
  return clamp(muldiv(diff, 1000, abs(b)), -99999, 99999);
}

// ---------------------------------------------------------------- formatting
// A script function cannot return a str: these give the int parts, the caller joins them with vnd / str / sub.
// v / scale (power of ten): sign is (v < 0), integer part d_whole, decimals sub(str(d_dec(v, scale)), 1, 6).
export function d_whole(v: int, scale: int): int {
  return abs(max(v, -LIMIT)) / clamp(scale, 1, 1000000);
}
// scale + remainder, so that dropping the first character keeps the leading zeros.
export function d_dec(v: int, scale: int): int {
  let sc: int = clamp(scale, 1, 1000000);
  return sc + abs(max(v, -LIMIT)) % sc;
}
// Short form of v ("1,2 Tr"): d_whole_s (signed), d_tenth_s, d_unit 0 none, 1 million, 2 billion.
function short10(v: int, u: int): int {   // |v| in tenths of the unit, rounded
  let step: int = u == 2 ? 100000000 : 100000;
  let a: int = abs(max(v, -LIMIT));
  return a / step + ((a % step) * 2 >= step ? 1 : 0);
}
export function d_unit(v: int): int {
  let a: int = abs(max(v, -LIMIT));
  if (a >= 1000000000 || (a >= 1000000 && short10(v, 1) >= 10000)) { return 2; }
  return a >= 1000000 ? 1 : 0;
}
export function d_whole_s(v: int): int {
  let u: int = d_unit(v);
  if (u == 0) { return v; }
  let w: int = short10(v, u) / 10;
  return v < 0 ? -w : w;
}
export function d_tenth_s(v: int): int {
  let u: int = d_unit(v);
  return u == 0 ? 0 : short10(v, u) % 10;
}

// ---------------------------------------------------------------- paging
export function d_pages(n: int, per: int): int {
  if (n <= 0 || per <= 0) { return 1; }
  return (n - 1) / per + 1;
}
// Page shown now when each page is held hold_s seconds.
export function d_page(n: int, per: int, hold_s: int): int {
  return now() / (clamp(hold_s, 1, 86400) * 1000) % d_pages(n, per);
}
// Index of the item on row (0..per-1) of page, -1 when the row is empty.
export function d_item(n: int, per: int, page: int, row: int): int {
  if (row < 0 || row >= per || page < 0) { return -1; }
  let i: int = page * per + row;
  return i < n ? i : -1;
}
