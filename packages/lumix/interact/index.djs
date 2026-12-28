// lumix/interact 1.0.0: poll (up to 8 options), raffle, a small timed state machine, rate-limited reports.
// Call i_step(dt) once per frame from update(): it moves the bars, the raffle wheel, the state timer and sends a
// report that was waiting for its turn. Every getter only reads, so it is safe in draw() and bindings.

import { emit } from "sys/control";

export const I_MAX = 8;
export const I_NMAX = 999;    // largest raffle

// ---- poll
let np = 0;                   // options (0: no poll yet)
let votes: int[8];
let pct: int[8];
let rem: int[8];
let bar: int[8];              // shown bar, 0..1000
let total = 0;
let lead = -1;

/** A new poll of n options (2..8), all at 0. */
export function i_poll(n: int) {
  np = clamp(n, 2, I_MAX);
  setall(votes, 0); setall(pct, 0); setall(bar, 0);
  total = 0;
  lead = -1;
}

export function i_poll_ok(): bool { return np > 0; }
export function i_options(): int { return np; }

// percentages by largest remainder (they add up to exactly 100) and the leader (ties: the lowest number)
function tally() {
  total = 0;
  lead = -1;
  for (let k = 0; k < np; k++) {
    total += votes[k];
    if (votes[k] > 0 && (lead < 0 || votes[k] > votes[lead])) { lead = k; }
  }
  if (total == 0) { setall(pct, 0); return; }
  let miss = 100;
  for (let k = 0; k < np; k++) {
    pct[k] = votes[k] * 100 / total;
    rem[k] = votes[k] * 100 % total;
    miss -= pct[k];
  }
  while (miss > 0) {
    let b = 0;
    for (let k = 1; k < np; k++) { if (rem[k] > rem[b]) { b = k; } }
    pct[b]++;
    rem[b] = -1;
    miss--;
  }
}

/** Adds n votes (may be negative) to option k (0..n-1); a count stays in 0..1000000. */
export function i_add(k: int, n: int) {
  if (k < 0 || k >= np) { return; }
  votes[k] = clamp(votes[k] + clamp(n, -1000000, 1000000), 0, 1000000);
  tally();
}

export function i_vote(k: int) { i_add(k, 1); }
export function i_votes(k: int): int { return k >= 0 && k < np ? votes[k] : 0; }
export function i_total(): int { return total; }
export function i_pct(k: int): int { return k >= 0 && k < np ? pct[k] : 0; }
/** Leading option 0..n-1, or -1 before the first vote. */
export function i_lead(): int { return lead; }
/** Smoothed share of option k, 0..1000: the width of its bar. */
export function i_bar(k: int): int { return k >= 0 && k < np ? bar[k] : 0; }

// ---- raffle: numbers 1..n, no number twice until the next i_raffle
let used: byte[999];
let nr = 0;                   // 0: no raffle yet
let left = 0;
let win = 0;                  // the number of the running or last draw
let spinms = 0;               // duration of the running draw (0: not spinning)
let spin_t = 0;
let turns = 0;                // numbers the wheel passes
let shown = 0;                // number on the wheel
let landed = false;

export function i_raffle(n: int, sd: int) {
  nr = clamp(n, 1, I_NMAX);
  left = nr;
  setall(used, 0);
  win = 0; spinms = 0; shown = 0; landed = false;
  seed(sd);
}

export function i_draw_ok(): bool { return nr > 0; }

/** Picks the winner and starts the wheel for ms. Returns the winner (the wheel shows it at the end), or 0 when the
 * wheel is still turning, no number is left or there is no raffle. */
export function i_spin(ms: time): int {
  if (spinms != 0 || left == 0) { return 0; }
  let r = rand(left);
  let i = 0;
  while (used[i] != 0 || r > 0) {
    if (used[i] == 0) { r--; }
    i++;
  }
  used[i] = 1;
  left--;
  win = i + 1;
  spinms = clamp(int(ms), 1, 60000);
  spin_t = 0;
  turns = clamp(2 * nr, 20, 60);
  shown = (win - 1 - turns % nr + nr) % nr + 1;
  return win;
}

export function i_spinning(): bool { return spinms != 0; }
/** Number on the wheel now (0 before the first draw). */
export function i_wheel(): int { return shown; }
/** The drawn number once the wheel has stopped, else 0. */
export function i_winner(): int { return spinms == 0 ? win : 0; }
/** True for the one frame in which the wheel stopped. */
export function i_landed(): bool { return landed; }
export function i_left(): int { return left; }

// ---- state machine: states are the scene's own numbers, the first is 0
let cur = 0;
let age = 0;
let wait = 0;                 // ms of the running timer (0: none)
let next = 0;
let fresh = false;            // entered since the last i_step
let entered = false;

/** Enters state s now; drops the running timer. */
export function i_goto(s: int) {
  cur = s;
  age = 0;
  wait = 0;
  fresh = true;
}

/** In ms go to state s (one timer: the last call wins). */
export function i_after(ms: time, s: int) {
  wait = age + clamp(int(ms), 1, 86400000);
  next = s;
}

export function i_state(): int { return cur; }
export function i_state_ms(): int { return age; }
/** Ms left of the timer, 0 without one. */
export function i_remain(): int { return wait > 0 ? wait - age : 0; }
/** True during one frame per change of state: after the i_step whose timer changed it, or the first i_step after
 * i_goto. */
export function i_entered(): bool { return entered; }

// ---- counter and reports (sys/control emit), at most one report per i_rate ms
let count = 0;
let rate = 500;
let gap = 500;
let waiting = false;
let wname: str(24) = "";
let wval = 0;

export function i_count_add(d: int): int { count += d; return count; }
export function i_count(): int { return count; }

/** Ms between two reports, 250..60000 (the card itself takes 4 a second, 8 in a burst). */
export function i_rate(ms: time) { rate = clamp(int(ms), 250, 60000); gap = rate; }

/** Sends emit(name, v), or keeps it until the rate allows. One report waits at a time: a newer one replaces it.
 * Returns true when it went out at once. name: up to 24 bytes. */
export function i_report(name: str, v: int): bool {
  if (gap >= rate && !waiting) {
    emit(name, v);
    gap = 0;
    return true;
  }
  wname = name;
  wval = v;
  waiting = true;
  return false;
}

// ---- per frame
export function i_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  for (let k = 0; k < np; k++) {
    let goal = total > 0 ? muldiv(votes[k], 1000, total) : 0;
    let diff = goal - bar[k];
    if (diff != 0) {
      let m = diff * min(d, 200) / 200;
      if (m == 0 && d > 0) { m = diff > 0 ? 1 : -1; }
      bar[k] += m;
    }
  }
  landed = false;
  if (spinms != 0) {
    spin_t += d;
    if (spin_t >= spinms) {
      spinms = 0;
      shown = win;
      landed = true;
    } else {
      // ease out: the numbers still to pass are turns * (time left)^3
      let q = muldiv(spinms - spin_t, 1000, spinms);
      let back = muldiv(turns, muldiv(q * q, q, 1000000), 1000);
      shown = (win - 1 - back % nr + nr) % nr + 1;
    }
  }
  age = min(age + d, 2000000000);
  if (wait > 0 && age >= wait) { i_goto(next); }
  entered = fresh;
  fresh = false;
  gap = min(gap + d, 60000);
  if (waiting && gap >= rate) {
    emit(wname, wval);
    waiting = false;
    gap = 0;
  }
}
