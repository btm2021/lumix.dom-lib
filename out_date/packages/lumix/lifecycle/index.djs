// lumix/lifecycle 0.1.0: the life of a component (a banner, a price row, an effect): idle -> enter -> run -> exit
// -> done, each phase with its time, driven by lc_step(dt). Up to 8 at once. Card-safe: no handles, no callbacks;
// the scene (or the component package) reads lc_phase / lc_t / lc_alpha / lc_changed each frame.
// Contract for component packages (README): <name>_start(), <name>_stop(), <name>_step(dt), <name>_paint(),
// <name>_duration() -> ms or -1; a component that wants enter/exit times takes a lifecycle slot and follows it.

/** Phase of a component. */
export enum Phase { idle, enter, run, exit, done }

const NLC = 8;

let cen: int[8];       // enter ms
let chold: int[8];     // run ms, 0: until lc_stop
let cex: int[8];       // exit ms
let cph: int[8];       // 0 idle 1 enter 2 run 3 exit 4 done
let cms: int[8];       // ms in the phase
let cchg: int[8];      // 2: changed by start/stop (seen after the next step), 1: changed in the last step
let cloop: int[8];     // 1: done -> enter again
let nlc = 0;

/** New component timing: enter ms, run ms (0: until lc_stop), exit ms. Starts idle. Returns the slot, -1 when full. */
export function lc_new(enter: time, hold: time, exit: time): int {
  if (nlc >= NLC) { return -1; }
  let c = nlc;
  nlc++;
  cen[c] = max(0, int(enter));
  chold[c] = max(0, int(hold));
  cex[c] = max(0, int(exit));
  return c;
}

function okc(c: int): bool {
  return c >= 0 && c < nlc;
}

/** Start (from any phase): enter, or run when enter is 0 ms. */
export function lc_start(c: int) {
  if (!okc(c)) { return; }
  cph[c] = cen[c] > 0 ? 1 : 2;
  cms[c] = 0;
  cchg[c] = 2;
}

/** Stop: exit now from enter or run (done at once when exit is 0 ms). Idle, exit and done stay as they are. */
export function lc_stop(c: int) {
  if (!okc(c) || cph[c] == 0 || cph[c] >= 3) { return; }
  cph[c] = cex[c] > 0 ? 3 : 4;
  cms[c] = 0;
  cchg[c] = 2;
}

/** Loop: after done, enter again (a rotating banner). */
export function lc_loop(c: int, on: bool) {
  if (okc(c)) { cloop[c] = on ? 1 : 0; }
}

// one phase forward (enter -> run -> exit -> done (-> enter when looping)); 0 ms phases are skipped
function adv(c: int) {
  let p = cph[c] + 1;
  if (p == 3 && cex[c] == 0) { p = 4; }
  if (p == 5) { p = cen[c] > 0 ? 1 : 2; }
  cph[c] = p;
  cchg[c] = 1;
}

// ms of the phase c is in, -1 when it has no end
function plen(c: int): int {
  let p = cph[c];
  if (p == 1) { return cen[c]; }
  if (p == 2) { return chold[c] == 0 ? -1 : chold[c]; }
  if (p == 3) { return cex[c]; }
  return -1;
}

/** Advance every component by dt. Call once per frame, then read lc_changed / lc_phase. */
export function lc_step(dt: time) {
  let d = clamp(int(dt), 0, 1000);
  let c = 0;
  while (c < nlc) {
    c++;
    let i = c - 1;
    cchg[i] = cchg[i] == 2 ? 1 : 0;
    if (cph[i] == 0) { continue; }
    if (cph[i] == 4 && cloop[i] == 0) { continue; }
    if (cph[i] == 4) { adv(i); cms[i] = 0; continue; }
    let ms = cms[i] + d;
    let ln = plen(i);
    let guard = 0;
    while (ln >= 0 && ms >= ln && guard < 4) {     // a long frame may cross more than one phase
      ms = ms - ln;
      adv(i);
      ln = plen(i);
      guard++;
      if (cph[i] == 4) { ms = 0; ln = -1; }
    }
    cms[i] = ms;
  }
}

/** Phase of c (idle for a bad slot). */
export function lc_phase(c: int): Phase {
  if (!okc(c)) { return Phase.idle; }
  let p = cph[c];
  if (p == 1) { return Phase.enter; }
  if (p == 2) { return Phase.run; }
  if (p == 3) { return Phase.exit; }
  if (p == 4) { return Phase.done; }
  return Phase.idle;
}

/** True for one step after a phase change (start/stop count from the next lc_step). */
export function lc_changed(c: int): bool {
  return okc(c) && cchg[c] == 1;
}

/** ms in the current phase. */
export function lc_ms(c: int): int {
  if (!okc(c)) { return 0; }
  return cms[c];
}

/** Progress in the current phase, Q16 (0 in a phase without an end). */
export function lc_t(c: int): int {
  if (!okc(c)) { return 0; }
  let ln = plen(c);
  if (ln <= 0) { return 0; }
  return muldiv(cms[c], 65536, ln);
}

/** 0..255: rises in enter, 255 in run, falls in exit, 0 idle and done. Feed it to alpha, or scale a move. */
export function lc_alpha(c: int): int {
  if (!okc(c)) { return 0; }
  let p = cph[c];
  if (p == 2) { return 255; }
  if (p == 1) { return muldiv(lc_t(c), 255, 65536); }
  if (p == 3) { return 255 - muldiv(lc_t(c), 255, 65536); }
  return 0;
}

/** enter + run + exit in ms, -1 when it runs until lc_stop. */
export function lc_duration(c: int): int {
  if (!okc(c)) { return 0; }
  if (chold[c] == 0) { return -1; }
  return cen[c] + chold[c] + cex[c];
}
