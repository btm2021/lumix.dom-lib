// lumix/data 0.1.0: the way user data comes into a scene. Fetch jobs over sys/net (HTTP and HTTPS, ADR-0156):
// schedule, one request at a time, the card's rate limit kept on this side (never E_RATE / E_BUSY from the lib's own
// traffic), retry with a cap and a growing wait, status and age of each job; push channels (sys/data subscribe) need
// no job; typed values with NaN and defaults; an error never stops the scene.
// The calls that name a data field or a string (get, post, pick, add, subscribe, age, request, text) stay in the
// scene: a .dpv function cannot take a data name or a string, and a module cannot declare data (README, "scene side").
import { status, cancel } from "sys/net";

/** "Not a number": a value that never arrived or did not convert (also sys/board's NA_VALUE). */
export const DT_NAN = -2147483647 - 1;
/** Results below 0 (ADR-0156 section 2), as dt_status() gives them. */
export const DT_E_NA = -1;
export const DT_E_ARG = -2;
export const DT_E_RATE = -3;
export const DT_E_BUSY = -4;
export const DT_E_NONET = -5;
export const DT_E_BIG = -6;
export const DT_E_TIMEOUT = -7;
export const DT_E_TLS = -8;
export const DT_E_IO = -9;
export const DT_E_PATH = -10;

let nj = 0;
let jper: int[8];      // period ms; 0: once (until dt_kick)
let jtry: int[8];      // attempts in a row before waiting for the next period
let jbk: int[8];       // first wait after a failure, ms (doubles each retry, capped at the period / 60 s)
let jnext: int[8];     // now() at which the job is due
let jfail: int[8];     // failures in a row
let jst: int[8];       // last finished result: HTTP code, < 0 error; DT_NAN none yet
let jok: int[8];       // now() of the last success; DT_NAN never
let jidle: bool[8];    // paused, or a one-shot job that is done / gave up
let fly = -1;          // job whose request is on the card
let tsent = 0;
let turn = -1;         // job that may send in this frame
let fin = -1;          // job that finished OK in this frame
let tok = 4;           // mirror of the card's fetch bucket (4, one more each 5 s; here each 5.2 s)
let ttok = 0;
let wake = 0;          // earliest jnext of the jobs that are not idle
let tlast = 0;

function wake_up() {
  wake = 2147483647;
  let i = 0;
  while (i < nj) {
    if (!jidle[i] && jnext[i] < wake) { wake = jnext[i]; }
    i = i + 1;
  }
}

/** New fetch job: due at once, then every period (0: once); tries attempts in a row (1..8) after a failure, the first
 * retry after backoff, then 2x, 4x... (capped at the period, 60 s for a one-shot job). Returns the job id 0..7, -1 full. */
export function dt_job(period: time, tries: int, backoff: time): int {
  if (nj >= 8) { return -1; }
  let j = nj;
  nj = nj + 1;
  jper[j] = max(int(period), 0);
  jtry[j] = clamp(tries, 1, 8);
  jbk[j] = clamp(int(backoff), 500, 600000);
  jnext[j] = now();
  jfail[j] = 0;
  jst[j] = DT_NAN;
  jok[j] = DT_NAN;
  jidle[j] = false;
  wake_up();
  return j;
}

function finish(j: int, s: int, t: int) {
  jst[j] = s;
  if (s >= 200 && s < 300) {
    jfail[j] = 0;
    jok[j] = t;
    fin = j;
    jnext[j] = t + jper[j];
    jidle[j] = jper[j] == 0;
  } else {
    jfail[j] = jfail[j] + 1;
    let capw = jper[j] > 0 ? jper[j] : 60000;
    let r = (jfail[j] - 1) % jtry[j];
    if (r + 1 < jtry[j]) {
      jnext[j] = t + min(jbk[j] << min(r, 10), capw);
    } else {
      jnext[j] = t + capw;          // gave up for this round: wait a period (one-shot: stop)
      jidle[j] = jper[j] == 0;
    }
  }
  if (s == DT_E_RATE) { tok = 0; ttok = t; }
  wake_up();
}

/** Once per frame, before dt_due(): reads the result of the request on the card and picks the job that may send.
 * About 15 steps when nothing is due, 40..70 on a frame that ends a request or picks a job (8 jobs). */
export function dt_step() {
  let t = now();
  fin = -1;
  turn = -1;
  if (t < tlast) {                  // now() restarted at 0 (every 2^31 ms): move every stored time with it
    let d = t - tlast;
    let i = 0;
    while (i < nj) {
      jnext[i] = jnext[i] + d;
      if (jok[i] != DT_NAN) { jok[i] = jok[i] + d; }
      i = i + 1;
    }
    tsent = tsent + d;
    ttok = ttok + d;
    wake_up();
  }
  tlast = t;
  while (tok < 4 && t - ttok >= 5200) { tok = tok + 1; ttok = ttok + 5200; }
  if (fly >= 0) {
    let s = status();
    if (s == 0 && t - tsent < 12000) { return; }   // the card ends every request within 10 s
    if (s == 0) { cancel(); s = DT_E_TIMEOUT; }
    let j = fly;
    fly = -1;
    finish(j, s, t);
  }
  if (tok <= 0 || t < wake) { return; }
  let k = 0;
  while (k < nj) {
    if (!jidle[k] && jnext[k] <= t && (turn < 0 || jnext[k] < jnext[turn])) { turn = k; }
    k = k + 1;
  }
}

/** true in the frame where job j may send: call get()/post() for it then, and give the result to dt_sent(). */
export function dt_due(j: int): bool { return j == turn && j >= 0; }

/** The result of the get()/post() call made for job j (0: the card took it). */
export function dt_sent(j: int, rc: int) {
  if (j < 0 || j >= nj) { return; }
  let t = now();
  turn = -1;
  if (tok >= 4) { ttok = t; }
  tok = tok - 1;
  if (rc == 0) {
    fly = j;
    tsent = t;
  } else {
    finish(j, rc, t);
  }
}

/** true in the one frame where job j ended with a 2xx: extra pick() calls on the same body go here. */
export function dt_done(j: int): bool { return j == fin && j >= 0; }
/** The last finished attempt of job j succeeded (2xx); a request running again does not clear it. */
export function dt_ok(j: int): bool { return j >= 0 && j < nj && jst[j] >= 200 && jst[j] < 300; }
/** Last finished result of job j: HTTP code, < 0 an error DT_E_*, DT_NAN none yet (or no such job). */
export function dt_status(j: int): int { return j >= 0 && j < nj ? jst[j] : DT_NAN; }
/** Failures in a row of job j. */
export function dt_fails(j: int): int { return j >= 0 && j < nj ? jfail[j] : 0; }
/** Time since the last success of job j; -1 ms never. */
export function dt_age(j: int): time {
  if (j < 0 || j >= nj || jok[j] == DT_NAN) { return -1ms; }
  return 1ms * (now() - jok[j]);
}
/** Job j succeeded within the last max. */
export function dt_fresh(j: int, max_age: time): bool {
  return j >= 0 && j < nj && jok[j] != DT_NAN && now() - jok[j] <= int(max_age);
}
/** A request is on the card; for job j. */
export function dt_busy(): bool { return fly >= 0; }
export function dt_running(j: int): bool { return j == fly && j >= 0; }
/** Job j is due now (a "refresh" button, a command); also wakes a finished one-shot job. */
export function dt_kick(j: int) {
  if (j < 0 || j >= nj || fly == j) { return; }
  jnext[j] = now();
  jfail[j] = 0;
  jidle[j] = false;
  wake_up();
}
/** Pauses (true) or resumes (false, due at once) job j. */
export function dt_pause(j: int, on: bool) {
  if (j < 0 || j >= nj) { return; }
  jidle[j] = on;
  if (!on) { jnext[j] = now(); }
  wake_up();
}

// ------------------------------------------------------------------ typed values

/** v is DT_NAN. */
export function dt_isnan(v: int): bool { return v == DT_NAN; }
/** v, or def when v is DT_NAN. */
export function dt_or(v: int, def: int): int { return v == DT_NAN ? def : v; }
/** v when it is a number within lo..hi, DT_NAN otherwise. */
export function dt_check(v: int, lo: int, hi: int): int { return v == DT_NAN || v < lo || v > hi ? DT_NAN : v; }